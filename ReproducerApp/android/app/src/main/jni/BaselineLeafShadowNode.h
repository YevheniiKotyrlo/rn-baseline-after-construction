#pragma once

#include <react/renderer/components/view/ConcreteViewShadowNode.h>
#include <react/renderer/core/ConcreteComponentDescriptor.h>

namespace facebook::react {

inline constexpr char BaselineLeafComponentName[] = "BaselineLeaf";

// Calls YogaLayoutableShadowNode::enableBaseline() where React Native has it.
template <typename ShadowNodeT>
void enableBaselineIfAvailable(ShadowNodeT& shadowNode) {
  if constexpr (requires { shadowNode.enableBaseline(); }) {
    shadowNode.enableBaseline();
  }
}

// A View that its constructor turns into a measured leaf, 50x80, whose
// baseline is 20 from its top: a component that decides from its props to lay
// out as a leaf decides there or later.
class BaselineLeafShadowNode final
    : public ConcreteViewShadowNode<BaselineLeafComponentName> {
 public:
  using Base = ConcreteViewShadowNode<BaselineLeafComponentName>;
  using Base::Base;

  static constexpr ShadowNodeTraits BaseTraits() {
    auto traits = Base::BaseTraits();
    traits.set(ShadowNodeTraits::Trait::LeafYogaNode);
    return traits;
  }

  BaselineLeafShadowNode(
      const ShadowNodeFragment& fragment,
      const ShadowNodeFamily::Shared& family,
      ShadowNodeTraits traits)
      : Base(fragment, family, traits) {
    traits_.set(ShadowNodeTraits::Trait::MeasurableYogaNode);
    enableMeasurement();
    traits_.set(ShadowNodeTraits::Trait::BaselineYogaNode);
    enableBaselineIfAvailable(*this);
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
};

using BaselineLeafComponentDescriptor =
    ConcreteComponentDescriptor<BaselineLeafShadowNode>;

} // namespace facebook::react
