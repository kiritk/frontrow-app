import React from 'react';
import {
  View, Text, StyleSheet, TouchableOpacity, ImageBackground, Image,
} from 'react-native';
import { LinearGradient } from 'expo-linear-gradient';
import { Ionicons } from '@expo/vector-icons';

import { FONTS } from '../theme/colors';
import { getTeamByName } from '../data/nflTeams';
import { getMLBTeamByName } from '../data/mlbTeams';
import { LocalEvent } from '../lib/localStorage';
import { parseEventDate } from '../lib/dates';
import { getBackgroundSource, getCardStyle, getTitleFont, getTitleText } from './EventCard';

// Horizontal ticket used on the Home list: a full-bleed photo with a
// dashed tear line and notches near the right edge, like a ticket stub.
export const TICKET_CARD_HEIGHT = 160;
export const HOME_BG = '#F4F2ED';

const STUB_WIDTH = 44;
const NOTCH = 20;
const DASHES = 12;

const startOfToday = () => {
  const d = new Date();
  return new Date(d.getFullYear(), d.getMonth(), d.getDate());
};

// Whole days from today until the event (negative once it has passed).
export const daysUntil = (dateString: string) =>
  Math.round((parseEventDate(dateString).getTime() - startOfToday().getTime()) / 86400000);

export const isUpcoming = (event: LocalEvent) => daysUntil(event.date) >= 0;

// "In 4 days", "Tomorrow", "Today"
export const soonLabel = (dateString: string) => {
  const n = daysUntil(dateString);
  if (n <= 0) return 'Today';
  if (n === 1) return 'Tomorrow';
  return `In ${n} days`;
};

export const formatLongDate = (dateString: string) =>
  parseEventDate(dateString).toLocaleDateString('en-US', {
    month: 'long', day: 'numeric', year: 'numeric',
  });

const getTeams = (event: LocalEvent) => {
  if (!event.home_team || !event.away_team) return null;
  if (event.sport === 'nfl') {
    return { home: getTeamByName(event.home_team.name), away: getTeamByName(event.away_team.name) };
  }
  if (event.sport === 'mlb') {
    return { home: getMLBTeamByName(event.home_team.name), away: getMLBTeamByName(event.away_team.name) };
  }
  return null;
};

// "Giants at Dodgers" for team games, otherwise the event title.
export const getTicketTitle = (event: LocalEvent) => {
  if (event.home_team && event.away_team && (event.sport === 'nfl' || event.sport === 'mlb')) {
    return `${event.away_team.name} at ${event.home_team.name}`;
  }
  return getTitleText(event.title, event.type);
};

const getVenueLine = (event: LocalEvent) => {
  if (event.venue && !event.venue.includes(',')) return event.venue;
  const parts = (event.venue_location || event.venue || '').split(',').map(s => s.trim()).filter(Boolean);
  return parts.slice(0, 2).join(', ');
};

interface TicketCardProps {
  event: LocalEvent;
  onPress?: () => void;
}

export default React.memo(function TicketCard({ event, onPress }: TicketCardProps) {
  const teams = getTeams(event);
  const bgSource = getBackgroundSource(event, teams?.home);
  const tint = getCardStyle(event.type, event.sport).gradientColors[1];
  const upcoming = isUpcoming(event);
  const isTeamGame = !!teams?.home && !!teams?.away;
  const title = getTicketTitle(event);
  const venue = getVenueLine(event);

  return (
    <TouchableOpacity activeOpacity={0.9} onPress={onPress} style={styles.shadow}>
      <View style={[styles.card, { backgroundColor: tint }]}>
        {bgSource ? (
          <ImageBackground source={bgSource} style={StyleSheet.absoluteFill} resizeMode="cover" />
        ) : null}
        <LinearGradient
          colors={['rgba(0,0,0,0.45)', 'rgba(0,0,0,0.05)', `${tint}E6`]}
          locations={[0, 0.45, 1]}
          style={StyleSheet.absoluteFill}
          pointerEvents="none"
        />

        <View style={styles.content}>
          <View style={styles.topRow}>
            <Text style={styles.date}>{formatLongDate(event.date)}</Text>
            {upcoming && (
              <View style={styles.soonPill}>
                <Text style={styles.soonText}>{soonLabel(event.date)}</Text>
              </View>
            )}
          </View>

          <View style={styles.bottomRow}>
            <View style={{ flex: 1 }}>
              {!!venue && <Text style={styles.venue} numberOfLines={1}>{venue}</Text>}
              <Text
                style={[
                  styles.title,
                  { fontFamily: isTeamGame ? FONTS.semiBold : getTitleFont(event.type) },
                ]}
                numberOfLines={1}
                adjustsFontSizeToFit
                minimumFontScale={0.7}
              >
                {title}
              </Text>
            </View>
            {isTeamGame && (
              <View style={styles.logos}>
                <Image source={teams!.away!.logo} style={styles.logo} />
                <Image source={teams!.home!.logo} style={[styles.logo, { marginLeft: -6 }]} />
              </View>
            )}
          </View>
        </View>

        {/* Ticket stub: dashed tear line with a notch at each end */}
        <View style={styles.tearLine} pointerEvents="none">
          {Array.from({ length: DASHES }).map((_, i) => (
            <View key={i} style={styles.dash} />
          ))}
        </View>
        <View style={[styles.notch, { top: -NOTCH / 2 }]} pointerEvents="none" />
        <View style={[styles.notch, { bottom: -NOTCH / 2 }]} pointerEvents="none" />
      </View>
    </TouchableOpacity>
  );
});

// Compact stand-in for the Upcoming section when nothing is coming up.
// About half the height of a ticket so it doesn't crowd past events.
export function UpcomingEmptyCard({ onAdd }: { onAdd: () => void }) {
  return (
    <View style={styles.empty}>
      <View style={styles.emptyIcon}>
        <Ionicons name="ticket-outline" size={22} color="#1e3a5f" />
      </View>
      <View style={{ flex: 1 }}>
        <Text style={styles.emptyTitle}>No upcoming events</Text>
        <Text style={styles.emptySub}>Got tickets? Add your event here.</Text>
      </View>
      <TouchableOpacity style={styles.emptyButton} onPress={onAdd} activeOpacity={0.85}>
        <Text style={styles.emptyButtonText}>Add</Text>
      </TouchableOpacity>
    </View>
  );
}

const styles = StyleSheet.create({
  shadow: {
    borderRadius: 18,
    shadowColor: '#1e3a5f',
    shadowOffset: { width: 0, height: 6 },
    shadowOpacity: 0.16,
    shadowRadius: 12,
    elevation: 4,
  },
  card: {
    height: TICKET_CARD_HEIGHT,
    borderRadius: 18,
    overflow: 'hidden',
  },
  content: {
    flex: 1,
    paddingTop: 16,
    paddingBottom: 14,
    paddingLeft: 18,
    paddingRight: STUB_WIDTH + 12,
    justifyContent: 'space-between',
  },
  topRow: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 8,
  },
  date: {
    fontFamily: FONTS.semiBold,
    fontSize: 16,
    color: '#FFFFFF',
    textShadowColor: 'rgba(0,0,0,0.35)',
    textShadowOffset: { width: 0, height: 1 },
    textShadowRadius: 4,
  },
  soonPill: {
    backgroundColor: '#FFFFFF',
    borderRadius: 10,
    paddingHorizontal: 8,
    paddingVertical: 2,
  },
  soonText: {
    fontFamily: FONTS.semiBold,
    fontSize: 11,
    color: '#1e3a5f',
  },
  bottomRow: {
    flexDirection: 'row',
    alignItems: 'flex-end',
  },
  venue: {
    fontFamily: FONTS.regular,
    fontSize: 12,
    color: 'rgba(255,255,255,0.85)',
    marginBottom: 2,
  },
  title: {
    fontSize: 24,
    color: '#FFFFFF',
    textShadowColor: 'rgba(0,0,0,0.35)',
    textShadowOffset: { width: 0, height: 1 },
    textShadowRadius: 4,
  },
  logos: {
    flexDirection: 'row',
    marginLeft: 8,
    marginBottom: 2,
  },
  logo: {
    width: 26,
    height: 26,
    borderRadius: 13,
    backgroundColor: '#FFFFFF',
    resizeMode: 'contain',
  },
  tearLine: {
    position: 'absolute',
    top: NOTCH / 2 + 2,
    bottom: NOTCH / 2 + 2,
    right: STUB_WIDTH,
    width: 1.5,
    justifyContent: 'space-between',
  },
  dash: {
    flex: 1,
    maxHeight: 6,
    width: 1.5,
    backgroundColor: 'rgba(255,255,255,0.75)',
  },
  notch: {
    position: 'absolute',
    right: STUB_WIDTH - NOTCH / 2 + 0.75,
    width: NOTCH,
    height: NOTCH,
    borderRadius: NOTCH / 2,
    backgroundColor: HOME_BG,
  },

  empty: {
    height: 76,
    borderRadius: 18,
    borderWidth: 1.5,
    borderStyle: 'dashed',
    borderColor: '#C9C2B3',
    backgroundColor: '#FBFAF7',
    flexDirection: 'row',
    alignItems: 'center',
    gap: 14,
    paddingLeft: 16,
    paddingRight: 14,
  },
  emptyIcon: {
    width: 40,
    height: 40,
    borderRadius: 12,
    backgroundColor: '#E9EDF3',
    alignItems: 'center',
    justifyContent: 'center',
  },
  emptyTitle: {
    fontFamily: FONTS.semiBold,
    fontSize: 15,
    color: '#1e3a5f',
  },
  emptySub: {
    fontFamily: FONTS.regular,
    fontSize: 13,
    color: '#5A6476',
    marginTop: 1,
  },
  emptyButton: {
    height: 36,
    paddingHorizontal: 16,
    borderRadius: 18,
    backgroundColor: '#1e3a5f',
    alignItems: 'center',
    justifyContent: 'center',
  },
  emptyButtonText: {
    fontFamily: FONTS.semiBold,
    fontSize: 14,
    color: '#FFFFFF',
  },
});
