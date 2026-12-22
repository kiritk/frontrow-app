import React, { useEffect, useState, useCallback, useMemo, useRef } from 'react';
import {
  View, Text, StyleSheet, TouchableOpacity, FlatList,
  RefreshControl, Animated, Easing,
} from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { LinearGradient } from 'expo-linear-gradient';
import { StatusBar } from 'expo-status-bar';
import { Ionicons } from '@expo/vector-icons';
import { useIsFocused, useNavigation } from '@react-navigation/native';
import * as Haptics from 'expo-haptics';
import { useAuth } from '../context/AuthContext';
import { fetchEvents as fetchEventsFromService, removeEvent } from '../lib/eventService';
import { openAddEvent } from '../lib/addEventControl';
import EventDetailView from '../components/EventDetailView';
import TicketCard, {
  UpcomingEmptyCard, HOME_BG, isUpcoming, soonLabel, getTicketTitle,
} from '../components/TicketCard';
import FilterChipMenu, { ChipOption } from '../components/FilterChipMenu';
import { LocalEvent } from '../lib/localStorage';
import { COLORS, FONTS } from '../theme/colors';
import { TAB_BAR_HEIGHT, TAB_BAR_BOTTOM_OFFSET } from '../theme/layout';
import { parseEventDate } from '../lib/dates';

type Event = LocalEvent;

type Row =
  | { kind: 'head'; key: string; title: string; right?: string; viewAll?: boolean }
  | { kind: 'card'; key: string; event: Event }
  | { kind: 'emptyUp'; key: string }
  | { kind: 'noMatch'; key: string };

const TYPE_LABELS: Record<string, string> = {
  sports: 'Sports',
  concert: 'Concert',
  theater: 'Theater',
  comedy: 'Comedy',
  landmark: 'Landmark',
  other: 'Other',
};

const HEADER_GRADIENT = ['#132A4A', '#1e3a5f', '#2A5289'] as const;
// Extra breathing room above the floating tab-bar pill.
const LIST_BOTTOM_CLEARANCE = 32;

const time = (e: Event) => parseEventDate(e.date).getTime();
const yearOf = (e: Event) => parseEventDate(e.date).getFullYear().toString();
const eventsLabel = (n: number) => (n === 1 ? '1 event' : `${n} events`);

export default function EventsScreen({ refreshKey }: { refreshKey?: number }) {
  const { user, localEventsVersion } = useAuth();
  const navigation = useNavigation<any>();
  const isFocused = useIsFocused();
  const insets = useSafeAreaInsets();
  const listBottomPadding =
    insets.bottom + TAB_BAR_BOTTOM_OFFSET + TAB_BAR_HEIGHT + LIST_BOTTOM_CLEARANCE;

  const [events, setEvents] = useState<Event[]>([]);
  const [refreshing, setRefreshing] = useState(false);
  const [page, setPage] = useState<'home' | 'upcoming'>('home');
  const [when, setWhen] = useState<'all' | 'upcoming'>('all');
  const [type, setType] = useState('all');
  const [year, setYear] = useState('all');
  const [selectedEvent, setSelectedEvent] = useState<Event | null>(null);
  const [detailVisible, setDetailVisible] = useState(false);
  const listAnim = useRef(new Animated.Value(1)).current;
  const detailAnim = useRef(new Animated.Value(0)).current;
  const listRef = useRef<FlatList<Row>>(null);

  const fetchEvents = useCallback(async () => {
    try {
      const allEvents = await fetchEventsFromService(user?.id);
      setEvents(allEvents);
      // Keep the open detail view in sync with the freshly-loaded data.
      setSelectedEvent(prev => (prev ? allEvents.find(e => e.id === prev.id) ?? prev : null));
    } catch (error) {
      console.error('Error fetching events:', error);
    }
  }, [user?.id]);

  useEffect(() => {
    fetchEvents();
  }, [fetchEvents, refreshKey, localEventsVersion]);

  const allUpcoming = useMemo(
    () => events.filter(isUpcoming).sort((a, b) => time(a) - time(b)),
    [events],
  );

  // ── Filter menus ───────────────────────────────────────────────────────
  const typeOptions = useMemo<ChipOption[]>(() => {
    const counts: Record<string, number> = {};
    events.forEach(e => { counts[e.type] = (counts[e.type] || 0) + 1; });
    return [
      { value: 'all', label: 'All types', count: events.length },
      ...Object.keys(TYPE_LABELS)
        .filter(t => counts[t])
        .map(t => ({ value: t, label: TYPE_LABELS[t], count: counts[t] })),
    ];
  }, [events]);

  const yearOptions = useMemo<ChipOption[]>(() => {
    const counts: Record<string, number> = {};
    events.forEach(e => { const y = yearOf(e); counts[y] = (counts[y] || 0) + 1; });
    return [
      { value: 'all', label: 'All years', count: events.length },
      ...Object.keys(counts)
        .sort((a, b) => Number(b) - Number(a))
        .map(y => ({ value: y, label: y, count: counts[y] })),
    ];
  }, [events]);

  // Drop a filter whose value no longer exists (e.g. after deleting events).
  useEffect(() => {
    if (type !== 'all' && !typeOptions.some(o => o.value === type)) setType('all');
    if (year !== 'all' && !yearOptions.some(o => o.value === year)) setYear('all');
  }, [typeOptions, yearOptions, type, year]);

  const anyFilter = when !== 'all' || type !== 'all' || year !== 'all';
  const clearFilters = () => { setWhen('all'); setType('all'); setYear('all'); };

  // ── List rows ──────────────────────────────────────────────────────────
  const rows = useMemo<Row[]>(() => {
    if (page === 'upcoming') {
      return allUpcoming.map(e => ({ kind: 'card', key: e.id, event: e }));
    }

    const matches = events.filter(e =>
      (type === 'all' || e.type === type) && (year === 'all' || yearOf(e) === year));
    const upcoming = matches.filter(isUpcoming).sort((a, b) => time(a) - time(b));
    const past = matches.filter(e => !isUpcoming(e)).sort((a, b) => time(b) - time(a));
    const out: Row[] = [];

    if (when === 'upcoming') {
      if (upcoming.length) {
        out.push({ kind: 'head', key: 'h-up', title: `Upcoming (${upcoming.length})` });
        upcoming.forEach(e => out.push({ kind: 'card', key: e.id, event: e }));
      }
    } else {
      if (upcoming.length) {
        // Home shows only the soonest event; "View all" opens the full list.
        out.push({ kind: 'head', key: 'h-up', title: `Upcoming (${upcoming.length})`, viewAll: true });
        out.push({ kind: 'card', key: upcoming[0].id, event: upcoming[0] });
      } else if (type === 'all' && year === 'all') {
        out.push({ kind: 'head', key: 'h-up', title: 'Upcoming' });
        out.push({ kind: 'emptyUp', key: 'empty-up' });
      }

      const thisYear = new Date().getFullYear().toString();
      let lastYear: string | null = null;
      past.forEach(e => {
        const y = yearOf(e);
        if (y !== lastYear) {
          const n = past.filter(p => yearOf(p) === y).length;
          out.push(y === thisYear
            ? { kind: 'head', key: `h-${y}`, title: 'Recent' }
            : { kind: 'head', key: `h-${y}`, title: y, right: eventsLabel(n) });
          lastYear = y;
        }
        out.push({ kind: 'card', key: e.id, event: e });
      });
    }

    if (!out.length) out.push({ kind: 'noMatch', key: 'no-match' });
    return out;
  }, [page, events, allUpcoming, when, type, year]);

  const onRefresh = async () => {
    setRefreshing(true);
    await fetchEvents();
    setRefreshing(false);
  };

  const handleDeleteEvent = async (eventId: string) => {
    try {
      await removeEvent(eventId, user?.id);
      setEvents(prev => prev.filter(e => e.id !== eventId));
    } catch (error) {
      console.error('Error deleting event:', error);
    }
  };

  const openDetail = useCallback((event: Event) => {
    Haptics.impactAsync(Haptics.ImpactFeedbackStyle.Light);
    setSelectedEvent(event);
    setDetailVisible(true);
    detailAnim.setValue(0);
    Animated.parallel([
      Animated.timing(listAnim, {
        toValue: 0, duration: 300, easing: Easing.out(Easing.cubic), useNativeDriver: true,
      }),
      Animated.timing(detailAnim, {
        toValue: 1, duration: 350, easing: Easing.out(Easing.cubic), useNativeDriver: true,
      }),
    ]).start();
  }, [listAnim, detailAnim]);

  const closeDetail = useCallback(() => {
    Animated.parallel([
      Animated.timing(detailAnim, {
        toValue: 0, duration: 250, easing: Easing.in(Easing.cubic), useNativeDriver: true,
      }),
      Animated.timing(listAnim, {
        toValue: 1, duration: 300, easing: Easing.out(Easing.cubic), useNativeDriver: true,
      }),
    ]).start(() => {
      setDetailVisible(false);
      setSelectedEvent(null);
      fetchEvents();
    });
  }, [detailAnim, listAnim, fetchEvents]);

  const goToPage = useCallback((next: 'home' | 'upcoming') => {
    setPage(next);
    listRef.current?.scrollToOffset({ offset: 0, animated: false });
  }, []);

  // Tapping the Events tab (even while already on it) returns to Home:
  // close the detail view, leave the Upcoming page and scroll to the top.
  useEffect(() => {
    const unsubscribe = navigation.addListener('tabPress' as any, () => {
      if (detailVisible) closeDetail();
      goToPage('home');
    });
    return unsubscribe;
  }, [navigation, detailVisible, closeDetail, goToPage]);

  const renderRow = useCallback(({ item }: { item: Row }) => {
    switch (item.kind) {
      case 'head':
        return (
          <View style={styles.sectionHead}>
            <Text style={styles.sectionTitle}>{item.title}</Text>
            {item.viewAll ? (
              <TouchableOpacity onPress={() => goToPage('upcoming')} hitSlop={10}>
                <Text style={styles.viewAll}>View all</Text>
              </TouchableOpacity>
            ) : item.right ? (
              <Text style={styles.sectionRight}>{item.right}</Text>
            ) : null}
          </View>
        );
      case 'card':
        return (
          <View style={styles.rowGap}>
            <TicketCard event={item.event} onPress={() => openDetail(item.event)} />
          </View>
        );
      case 'emptyUp':
        return (
          <View style={styles.rowGap}>
            <UpcomingEmptyCard onAdd={openAddEvent} />
          </View>
        );
      case 'noMatch':
        return (
          <View style={styles.noMatch}>
            <Text style={styles.noMatchTitle}>No events match these filters</Text>
            <TouchableOpacity onPress={clearFilters} hitSlop={10}>
              <Text style={styles.viewAll}>Clear filters</Text>
            </TouchableOpacity>
          </View>
        );
    }
  }, [goToPage, openDetail]);

  const upCount = allUpcoming.length;
  const next = allUpcoming[0];

  return (
    <View style={styles.root}>
      {isFocused && <StatusBar style="light" />}
      <Animated.View
        style={{
          flex: 1,
          opacity: listAnim,
          transform: [{ translateY: listAnim.interpolate({ inputRange: [0, 1], outputRange: [20, 0] }) }],
        }}
        pointerEvents={detailVisible ? 'none' : 'auto'}
      >
        <LinearGradient
          colors={HEADER_GRADIENT}
          locations={[0, 0.55, 1]}
          style={[styles.header, { paddingTop: insets.top + 12 }]}
        >
          {page === 'home' ? (
            <View style={styles.headerRow}>
              <Text style={styles.logo}>Front Row</Text>
              <TouchableOpacity
                onPress={() => navigation.navigate('Profile')}
                hitSlop={8}
                accessibilityLabel="Profile"
              >
                <Ionicons name="person-circle-outline" size={34} color={COLORS.white} />
              </TouchableOpacity>
            </View>
          ) : (
            <View>
              <TouchableOpacity
                style={styles.backButton}
                onPress={() => goToPage('home')}
                accessibilityLabel="Back"
              >
                <Ionicons name="chevron-back" size={20} color={COLORS.white} />
              </TouchableOpacity>
              <Text style={styles.pageTitle}>
                {upCount === 1 ? '1 Upcoming Event' : `${upCount} Upcoming Events`}
              </Text>
              {next && (
                <Text style={styles.pageSub} numberOfLines={1}>
                  Next up: {getTicketTitle(next)}, {soonLabel(next.date).toLowerCase()}
                </Text>
              )}
            </View>
          )}
        </LinearGradient>

        <View style={styles.sheet}>
          {page === 'home' && (
            <View style={styles.filterRow}>
              <FilterChipMenu
                label="All events"
                value={when}
                defaultValue="all"
                options={[
                  { value: 'all', label: 'All events', count: events.length },
                  { value: 'upcoming', label: 'Upcoming', count: upCount },
                ]}
                onSelect={v => setWhen(v as 'all' | 'upcoming')}
              />
              <FilterChipMenu label="Type" value={type} defaultValue="all" options={typeOptions} onSelect={setType} />
              <FilterChipMenu label="Year" value={year} defaultValue="all" options={yearOptions} onSelect={setYear} />
              {anyFilter && (
                <TouchableOpacity onPress={clearFilters} hitSlop={8} style={{ marginLeft: 'auto' }}>
                  <Text style={styles.clear}>Clear</Text>
                </TouchableOpacity>
              )}
            </View>
          )}

          <FlatList
            ref={listRef}
            data={rows}
            renderItem={renderRow}
            keyExtractor={item => item.key}
            contentContainerStyle={[styles.listContent, page === 'upcoming' && { paddingTop: 18 }]}
            ListFooterComponent={<View style={{ height: listBottomPadding }} />}
            showsVerticalScrollIndicator={false}
            refreshControl={
              <RefreshControl refreshing={refreshing} onRefresh={onRefresh} tintColor={COLORS.navy} />
            }
          />
        </View>
      </Animated.View>

      {detailVisible && selectedEvent && (
        <EventDetailView
          event={selectedEvent}
          onClose={closeDetail}
          onDelete={() => handleDeleteEvent(selectedEvent.id)}
          onUpdate={fetchEvents}
          animValue={detailAnim}
        />
      )}
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    flex: 1,
    backgroundColor: HOME_BG,
  },
  header: {
    paddingHorizontal: 16,
    paddingBottom: 36,
  },
  headerRow: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
  },
  logo: {
    fontFamily: FONTS.instrumentSerifItalic,
    fontSize: 27,
    color: COLORS.white,
  },
  backButton: {
    width: 36,
    height: 36,
    borderRadius: 18,
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.35)',
    alignItems: 'center',
    justifyContent: 'center',
    marginBottom: 14,
  },
  pageTitle: {
    fontFamily: FONTS.semiBold,
    fontSize: 28,
    color: COLORS.white,
    letterSpacing: -0.3,
  },
  pageSub: {
    fontFamily: FONTS.regular,
    fontSize: 14,
    color: 'rgba(255,255,255,0.75)',
    marginTop: 4,
  },
  sheet: {
    flex: 1,
    marginTop: -22,
    borderTopLeftRadius: 24,
    borderTopRightRadius: 24,
    backgroundColor: HOME_BG,
    overflow: 'hidden',
  },
  filterRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
    paddingHorizontal: 16,
    paddingTop: 18,
    paddingBottom: 4,
  },
  clear: {
    fontFamily: FONTS.medium,
    fontSize: 14,
    color: COLORS.navy,
    textDecorationLine: 'underline',
  },
  listContent: {
    paddingHorizontal: 16,
  },
  rowGap: {
    marginBottom: 12,
  },
  sectionHead: {
    flexDirection: 'row',
    alignItems: 'baseline',
    justifyContent: 'space-between',
    paddingTop: 14,
    paddingBottom: 10,
    paddingHorizontal: 4,
  },
  sectionTitle: {
    fontFamily: FONTS.semiBold,
    fontSize: 17,
    color: COLORS.navy,
  },
  sectionRight: {
    fontFamily: FONTS.regular,
    fontSize: 13,
    color: COLORS.gray,
  },
  viewAll: {
    fontFamily: FONTS.medium,
    fontSize: 14,
    color: COLORS.navy,
  },
  noMatch: {
    alignItems: 'center',
    paddingTop: 48,
    gap: 10,
  },
  noMatchTitle: {
    fontFamily: FONTS.medium,
    fontSize: 16,
    color: COLORS.navy,
  },
});
