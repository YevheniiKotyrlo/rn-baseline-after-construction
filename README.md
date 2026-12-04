# A shadow node whose new props ask for a baseline can't connect Yoga's baseline function

React Native 0.90.0-nightly-20261204-82ae0577d, from the [React Native reproducer template](https://github.com/react-native-community/reproducer-react-native), on Android.

`ReproducerApp/android/app/src/main/jni/BaselineLeafShadowNode.h` is a C++ component, `BaselineLeaf`, registered in `OnLoad.cpp`: a measured leaf, 50x80, whose `baseline()` answers 20 while its `answersBaseline` prop is true. Its first revision hands `BaselineYogaNode` to the constructor that reads it; a clone, which takes its source's traits and Yoga node, can only set the trait itself, and calls `enableBaseline()` where React Native has it.

`App.tsx` renders two rows, each a 50x40 blue box and a red leaf with `alignItems: 'baseline'`:

1. `from-the-start`: the leaf's first props ask for its baseline;
2. `after-first-layout`: the leaf's props ask for it once the row has laid out, so a clone takes them.

Aligned on their baselines, a box sits at y 0 and its leaf at y 20. Each row logs and shows where its box and leaf sit, measured with `measureLayout` against the row.

## Steps

By hand, on an Android device:

1. Build and install the release APK: `cd ReproducerApp && yarn install && cd android && ./gradlew assembleRelease && adb install -r app/build/outputs/apk/release/app-release.apk`.
2. Open the app. The first row reads `from-the-start answersBaseline=true box y=0 leaf y=20`. The second reads `after-first-layout answersBaseline=true box y=40 leaf y=0`: its leaf's bottom edge lines up with the box's, on its bottom edge rather than on its baseline.

Scripted: `bash ./reproduce.sh`, with one Android device attached (`ANDROID_SERIAL` picks one of several) and node, yarn and a JDK installed, builds and installs the app, reads the lines the app logs, and takes a screenshot. It exits 1 while the second row's leaf sits on its bottom edge (box y 40, leaf y 0), 0 once it sits on its baseline (box y 0, leaf y 20), and 2 when a step fails, the first row's leaf off its baseline among them. The screenshot lands in `screenshot.png`.
