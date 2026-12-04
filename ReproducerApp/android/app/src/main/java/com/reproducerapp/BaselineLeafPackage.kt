package com.reproducerapp

import android.view.View
import com.facebook.react.ReactPackage
import com.facebook.react.bridge.NativeModule
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.uimanager.SimpleViewManager
import com.facebook.react.uimanager.ThemedReactContext
import com.facebook.react.uimanager.ViewManager
import com.facebook.react.uimanager.annotations.ReactProp

class BaselineLeafManager : SimpleViewManager<View>() {
  override fun getName(): String = "BaselineLeaf"

  override fun createViewInstance(reactContext: ThemedReactContext): View = View(reactContext)

  // The prop decides the shadow node's layout alone; the view draws nothing of it.
  @ReactProp(name = "answersBaseline")
  fun setAnswersBaseline(view: View, answersBaseline: Boolean) = Unit
}

class BaselineLeafPackage : ReactPackage {
  override fun createNativeModules(reactContext: ReactApplicationContext): List<NativeModule> =
      emptyList()

  override fun createViewManagers(reactContext: ReactApplicationContext): List<ViewManager<*, *>> =
      listOf(BaselineLeafManager())
}
