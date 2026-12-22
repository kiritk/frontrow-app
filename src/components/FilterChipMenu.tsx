import React, { useRef, useState } from 'react';
import {
  View, Text, StyleSheet, TouchableOpacity, Modal, Pressable, Dimensions, ScrollView,
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { COLORS, FONTS } from '../theme/colors';

export interface ChipOption {
  value: string;
  label: string;
  count?: number;
}

interface FilterChipMenuProps {
  label: string;        // shown on the chip while the default option is selected
  value: string;
  defaultValue: string;
  options: ChipOption[];
  onSelect: (value: string) => void;
}

const MENU_WIDTH = 200;
const { width: SCREEN_WIDTH } = Dimensions.get('window');

// A filter chip that opens a small menu anchored right under it.
export default function FilterChipMenu({ label, value, defaultValue, options, onSelect }: FilterChipMenuProps) {
  const chipRef = useRef<View>(null);
  const [anchor, setAnchor] = useState<{ x: number; y: number } | null>(null);

  const active = value !== defaultValue;
  const selected = options.find(o => o.value === value);
  const chipText = active ? selected?.label ?? label : label;

  const open = () => {
    chipRef.current?.measureInWindow((x, y, _w, h) => {
      const left = Math.max(16, Math.min(x, SCREEN_WIDTH - MENU_WIDTH - 16));
      setAnchor({ x: left, y: y + h + 6 });
    });
  };

  const choose = (next: string) => {
    onSelect(next);
    setAnchor(null);
  };

  return (
    <>
      <View ref={chipRef} collapsable={false}>
        <TouchableOpacity
          style={[styles.chip, active && styles.chipActive]}
          onPress={open}
          activeOpacity={0.8}
        >
          <Text style={[styles.chipText, active && styles.chipTextActive]} numberOfLines={1}>
            {chipText}
          </Text>
          <Ionicons
            name="chevron-down"
            size={13}
            color={active ? COLORS.white : COLORS.navy}
            style={{ marginLeft: 4 }}
          />
        </TouchableOpacity>
      </View>

      <Modal visible={!!anchor} transparent animationType="fade" onRequestClose={() => setAnchor(null)}>
        <Pressable style={StyleSheet.absoluteFill} onPress={() => setAnchor(null)}>
          {anchor && (
            <Pressable style={[styles.menu, { top: anchor.y, left: anchor.x }]} onPress={() => {}}>
              <ScrollView bounces={false} style={{ maxHeight: 320 }}>
                {options.map(opt => {
                  const isSelected = opt.value === value;
                  return (
                    <TouchableOpacity
                      key={opt.value}
                      style={[styles.item, isSelected && styles.itemSelected]}
                      onPress={() => choose(opt.value)}
                      activeOpacity={0.7}
                    >
                      <Text style={[styles.itemText, isSelected && styles.itemTextSelected]}>
                        {opt.label}
                      </Text>
                      {opt.count !== undefined && <Text style={styles.count}>{opt.count}</Text>}
                    </TouchableOpacity>
                  );
                })}
              </ScrollView>
            </Pressable>
          )}
        </Pressable>
      </Modal>
    </>
  );
}

const styles = StyleSheet.create({
  chip: {
    flexDirection: 'row',
    alignItems: 'center',
    height: 36,
    paddingHorizontal: 14,
    borderRadius: 18,
    borderWidth: 1,
    borderColor: '#D9D4C8',
    backgroundColor: COLORS.white,
  },
  chipActive: {
    backgroundColor: COLORS.navy,
    borderColor: COLORS.navy,
  },
  chipText: {
    fontFamily: FONTS.medium,
    fontSize: 14,
    color: COLORS.navy,
  },
  chipTextActive: {
    color: COLORS.white,
  },
  menu: {
    position: 'absolute',
    width: MENU_WIDTH,
    backgroundColor: COLORS.white,
    borderRadius: 14,
    padding: 6,
    shadowColor: '#000',
    shadowOffset: { width: 0, height: 8 },
    shadowOpacity: 0.18,
    shadowRadius: 20,
    elevation: 10,
  },
  item: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'space-between',
    height: 42,
    paddingHorizontal: 12,
    borderRadius: 10,
  },
  itemSelected: {
    backgroundColor: '#F1EFEA',
  },
  itemText: {
    fontFamily: FONTS.regular,
    fontSize: 15,
    color: COLORS.navy,
  },
  itemTextSelected: {
    fontFamily: FONTS.semiBold,
  },
  count: {
    fontFamily: FONTS.regular,
    fontSize: 13,
    color: COLORS.gray,
  },
});
