# A shadow node can't answer its baseline unless its traits ask for it at construction

React Native 0.90.0-nightly-20261204-82ae0577d, from the [React Native reproducer template](https://github.com/react-native-community/reproducer-react-native), on Android.

`ReproducerApp/android/app/src/main/jni/BaselineLeafShadowNode.h` is a C++ component, `BaselineLeaf`, registered in `OnLoad.cpp`. Its constructor turns it into a measured leaf, 50x80, the way a component that decides its layout from its props does: it sets `MeasurableYogaNode` and calls `enableMeasurement()`, then sets `BaselineYogaNode`, and calls `enableBaseline()` where React Native has it. Its `baseline()` answers 20.

`App.tsx` puts it in a row with `alignItems: 'baseline'` beside a 50x40 View, whose baseline is its bottom edge. Aligned on their baselines, the box sits at y 0 and the leaf at y 20.

## Steps

By hand, on an Android device:

1. Build and install the release APK: `cd ReproducerApp && yarn install && cd android && ./gradlew assembleRelease && adb install -r app/build/outputs/apk/release/app-release.apk`.
2. Open the app. The red leaf's top lines up with the blue box's bottom edge, and the line under the row reads `box y=40 leaf y=0`: the leaf sits on its bottom edge rather than on its baseline.

Scripted: `./reproduce.sh`, with one Android device attached (`ANDROID_SERIAL` picks one of several) and node, yarn and a JDK installed, builds and installs the app, reads the layout the app logs from each View's `onLayout`, and takes a screenshot. It exits 1 while the leaf sits on its bottom edge (box y 40, leaf y 0), 0 once it sits on its baseline (box y 0, leaf y 20), and 2 when a step fails. The screenshot lands in `screenshot.png`.
