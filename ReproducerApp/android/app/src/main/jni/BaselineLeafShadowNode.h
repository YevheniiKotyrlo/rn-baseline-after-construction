#pragma once

#include <react/renderer/components/view/ConcreteViewShadowNode.h>
#include <react/renderer/components/view/ViewProps.h>
#include <react/renderer/core/ConcreteComponentDescriptor.h>
#include <react/renderer/core/PropsMacros.h>
#include <react/renderer/core/propsConversions.h>

namespace facebook::react {

inline constexpr char BaselineLeafComponentName[] = "BaselineLeaf";

class BaselineLeafProps final : public ViewProps {
 public:
  BaselineLeafProps() = default;
  BaselineLeafProps(
      const PropsParserContext& context,
      const BaselineLeafProps& sourceProps,
      const RawProps& rawProps)
      : ViewProps(context, sourceProps, rawProps),
        answersBaseline(convertRawProp(
            context,
            rawProps,
            "answersBaseline",
            sourceProps.answersBaseline,
            false)) {}

  void setProp(
      const PropsParserContext& context,
      RawPropsPropNameHash hash,
      const char* propName,
      const RawValue& value) {
    ViewProps::setProp(context, hash, propName, value);
    static auto defaults = BaselineLeafProps{};
    switch (hash) {
      RAW_SET_PROP_SWITCH_CASE_BASIC(answersBaseline);
    }
  }

  bool answersBaseline{false};
};

// Calls YogaLayoutableShadowNode::enableBaseline() where React Native has it.
template <typename ShadowNodeT>
void enableBaselineIfAvailable(ShadowNodeT& shadowNode) {
  if constexpr (requires { shadowNode.enableBaseline(); }) {
    shadowNode.enableBaseline();
  }
}

// A measured leaf, 50x80, that answers a baseline 20 from its top while its
// `answersBaseline` prop is true.
class BaselineLeafShadowNode final
    : public ConcreteViewShadowNode<
          BaselineLeafComponentName,
          BaselineLeafProps> {
 public:
  using Base =
      ConcreteViewShadowNode<BaselineLeafComponentName, BaselineLeafProps>;

  static constexpr ShadowNodeTraits BaseTraits() {
    auto traits = Base::BaseTraits();
    traits.set(ShadowNodeTraits::Trait::LeafYogaNode);
    traits.set(ShadowNodeTraits::Trait::MeasurableYogaNode);
    return traits;
  }

  // The first revision hands the trait to the constructor that reads it.
  BaselineLeafShadowNode(
      const ShadowNodeFragment& fragment,
      const ShadowNodeFamily::Shared& family,
      ShadowNodeTraits traits)
      : Base(fragment, family, withBaselineIfAsked(traits, *fragment.props)) {}

  // A clone takes its source's traits and Yoga node, so new props that ask
  // for a baseline can only set the trait here.
  BaselineLeafShadowNode(
      const ShadowNode& sourceShadowNode,
      const ShadowNodeFragment& fragment)
      : Base(sourceShadowNode, fragment) {
    if (getConcreteProps().answersBaseline) {
      traits_.set(ShadowNodeTraits::Trait::BaselineYogaNode);
      enableBaselineIfAvailable(*this);
    }
  }

  Size measureContent(
      const LayoutContext& /*layoutContext*/,
      const LayoutConstraints& /*layoutConstraints*/) const override {
    return {.width = 50, .height = 80};
  }

  Float baseline(const LayoutContext& /*layoutContext*/, Size /*size*/)
      const override {
    return 20;
  }

 private:
  static ShadowNodeTraits withBaselineIfAsked(
      ShadowNodeTraits traits,
      const facebook::react::Props& props) {
    if (static_cast<const BaselineLeafProps&>(props).answersBaseline) {
      traits.set(ShadowNodeTraits::Trait::BaselineYogaNode);
    }
    return traits;
  }
};

using BaselineLeafComponentDescriptor =
    ConcreteComponentDescriptor<BaselineLeafShadowNode>;

} // namespace facebook::react
