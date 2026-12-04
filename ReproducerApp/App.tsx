import React, {useLayoutEffect, useRef, useState} from 'react';
import {
  requireNativeComponent,
  StyleSheet,
  Text,
  View,
  type ViewProps,
} from 'react-native';

// BaselineLeafShadowNode.h: a 50x80 leaf whose baseline is 20 from its top
// while `answersBaseline` is true.
const BaselineLeaf = requireNativeComponent<
  ViewProps & {answersBaseline: boolean}
>('BaselineLeaf');

type RowName = 'from-the-start' | 'after-first-layout';

// A 50x40 box and the leaf, aligned on their baselines. The leaf answers its
// baseline from its first props, or from the props of its first clone.
function BaselineRow({name}: {name: RowName}): React.JSX.Element {
  const row = useRef<View>(null);
  const box = useRef<View>(null);
  const leaf = useRef<React.ElementRef<typeof BaselineLeaf>>(null);
  const [answersBaseline, setAnswersBaseline] = useState(
    name === 'from-the-start',
  );
  const [laidOut, setLaidOut] = useState('');

  useLayoutEffect(() => {
    if (!row.current || !box.current || !leaf.current) {
      return;
    }
    const rowNode = row.current;
    const leafNode = leaf.current;
    box.current.measureLayout(rowNode, (_boxX, boxTop) => {
      leafNode.measureLayout(rowNode, (_leafX, leafTop) => {
        const line = `${name} answersBaseline=${answersBaseline} box y=${boxTop} leaf y=${leafTop}`;
        console.log(`baseline-reproducer: ${line}`);
        setLaidOut(line);
        if (!answersBaseline) {
          setAnswersBaseline(true);
        }
      });
    });
  }, [name, answersBaseline]);

  return (
    <View style={styles.section}>
      <View ref={row} style={styles.row}>
        <View ref={box} style={styles.box} />
        <BaselineLeaf
          ref={leaf}
          answersBaseline={answersBaseline}
          style={styles.leaf}
        />
      </View>
      <Text style={styles.result}>{laidOut}</Text>
    </View>
  );
}

export default function App(): React.JSX.Element {
  return (
    <View style={styles.screen}>
      <BaselineRow name="from-the-start" />
      <BaselineRow name="after-first-layout" />
    </View>
  );
}

const styles = StyleSheet.create({
  screen: {flex: 1, paddingTop: 96, paddingHorizontal: 24, rowGap: 32},
  section: {rowGap: 12},
  row: {flexDirection: 'row', alignItems: 'baseline', columnGap: 10},
  box: {width: 50, height: 40, backgroundColor: 'blue'},
  leaf: {backgroundColor: 'red'},
  result: {fontSize: 16},
});
