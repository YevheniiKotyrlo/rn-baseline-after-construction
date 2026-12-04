import React, {useState} from 'react';
import {
  type LayoutChangeEvent,
  requireNativeComponent,
  StyleSheet,
  Text,
  View,
  type ViewProps,
} from 'react-native';

// BaselineLeafShadowNode.h: a 50x80 leaf whose baseline is 20 from its top.
const BaselineLeaf = requireNativeComponent<ViewProps>('BaselineLeaf');

type Tops = {box?: number; leaf?: number};

export default function App(): React.JSX.Element {
  const [tops, setTops] = useState<Tops>({});
  const onLayoutOf = (name: keyof Tops) => (event: LayoutChangeEvent) => {
    const top = event.nativeEvent.layout.y;
    setTops(previous => ({...previous, [name]: top}));
  };
  const laidOut = tops.box !== undefined && tops.leaf !== undefined;
  if (laidOut) {
    console.log(`baseline-reproducer: box y=${tops.box} leaf y=${tops.leaf}`);
  }
  return (
    <View style={styles.screen}>
      <View style={styles.row}>
        <View style={styles.box} onLayout={onLayoutOf('box')} />
        <BaselineLeaf style={styles.leaf} onLayout={onLayoutOf('leaf')} />
      </View>
      <Text style={styles.result}>
        {laidOut
          ? `box y=${tops.box} leaf y=${tops.leaf}`
          : 'laying out'}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: {flex: 1, paddingTop: 120, paddingHorizontal: 24},
  row: {flexDirection: 'row', alignItems: 'baseline', columnGap: 10},
  box: {width: 50, height: 40, backgroundColor: 'blue'},
  leaf: {backgroundColor: 'red'},
  result: {marginTop: 24, fontSize: 18},
});
