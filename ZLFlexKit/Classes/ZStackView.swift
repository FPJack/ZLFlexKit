//
//  ZStackView.swift
//  ZLFlexKit
//
//  层叠容器：仅提供 DSL 方式添加子视图，后添加的在上层
//  子视图的布局约束由使用者自行设置（可直接在 DSL 中写 view.box 链式约束）
//

import UIKit

/// 允许直接放 view.box，例如：red.box.top(16).leading(16).size(w: 80, h: 60)
extension LayoutBox: StackViewDSL {
    public func getDslView() -> UIView? {
        view
    }
}

// MARK: - ZStackView

/// 内边距使用 view 自带的 directionalLayoutMargins，子视图相对父视图的约束贴 layoutMarginsGuide
@objc(ZLZStackView)
open class ZStackView: UIView {

    public override init(frame: CGRect) {
        super.init(frame: frame)
        // 默认边距为 0（UIView 默认是 8），且不叠加安全区域
        directionalLayoutMargins = .zero
        insetsLayoutMarginsFromSafeArea = false
    }

    /// xib / storyboard 创建时保留 IB 中设置的 layoutMargins
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
    }

    /// DSL 构造
    ///
    ///     ZStackView(margins: .all(8)) {
    ///         bgView.box.edgesZero()
    ///         red.box.top(16).leading(16).size(w: 80, h: 60)
    ///     }
    ///
    /// - Parameter margins: 内边距（directionalLayoutMargins），可选，默认 .zero
    public convenience init(margins: EdgeInsets = .zero,
                            @StackViewBuilder builder: () -> [StackViewDSL]) {
        self.init(frame: .zero)
        directionalLayoutMargins = margins.directionalEdgeInsets
        addViews(builder: builder)
    }

    /// DSL 追加子视图
    @discardableResult
    public func addViews(@StackViewBuilder builder: () -> [StackViewDSL]) -> Self {
        builder().forEach { component in
            if let view = component.getDslView() {
                addSubview(view)
            }
        }
        return self
    }
    
    @discardableResult
    public func assignToPtr(_ ptr: AutoreleasingUnsafeMutablePointer<ZStackView>?) -> ZStackView {
        if let ptr = ptr {
            ptr.pointee = self
        }
        return self
    }
}
