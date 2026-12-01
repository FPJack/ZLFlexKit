//
//  ZLLayout.swift
//  ZLFlexKit
//
//  Created by admin on 2026/4/24.
//

import UIKit
import ObjectiveC

// MARK: - Utility Functions

// MARK: - Layout

public protocol NumberConvertible {
    var doubleValue: Double { get }
}

public extension NumberConvertible {
    var cgFloat: CGFloat { CGFloat(doubleValue) }
}

extension Int:     NumberConvertible { public var doubleValue: Double { Double(self) } }
extension Int8:    NumberConvertible { public var doubleValue: Double { Double(self) } }
extension Int16:   NumberConvertible { public var doubleValue: Double { Double(self) } }
extension Int32:   NumberConvertible { public var doubleValue: Double { Double(self) } }
extension Int64:   NumberConvertible { public var doubleValue: Double { Double(self) } }
extension UInt:    NumberConvertible { public var doubleValue: Double { Double(self) } }
extension Float:   NumberConvertible { public var doubleValue: Double { Double(self) } }
extension Double:  NumberConvertible { public var doubleValue: Double { self } }
extension CGFloat: NumberConvertible { public var doubleValue: Double { Double(self) } }

fileprivate struct _ConstraintWrapper: Hashable {

   weak var firstItem: AnyObject?

   weak var secondItem: AnyObject?

    var firstAttribute: NSLayoutConstraint.Attribute {
        constraint.firstAttribute
    }

    var secondAttribute: NSLayoutConstraint.Attribute {
        constraint.secondAttribute
    }

    var relation: NSLayoutConstraint.Relation {
        constraint.relation
    }

    let constraint: NSLayoutConstraint
    init(_ constraint: NSLayoutConstraint) {
        self.firstItem = constraint.firstItem
        self.secondItem = constraint.secondItem
        self.constraint = constraint

    }
    static func == (lhs: _ConstraintWrapper, rhs: _ConstraintWrapper) -> Bool {
        return lhs.firstItem === rhs.firstItem &&
        lhs.secondItem === rhs.secondItem &&
        lhs.firstAttribute == rhs.firstAttribute &&
        lhs.secondAttribute == rhs.secondAttribute &&
        lhs.relation == rhs.relation
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(firstAttribute)
        hasher.combine(secondAttribute)
        hasher.combine(relation)
        hasher.combine(firstItem.map(ObjectIdentifier.init))
        hasher.combine(secondItem.map(ObjectIdentifier.init))
    }
}

///约束类型
enum InstallMode {
    case add
    case update
    case remake
}

fileprivate class ConstraintStorage {
    
    fileprivate  lazy var constraints: [_ConstraintWrapper] = []
    
    fileprivate lazy var tempConstraints: [_ConstraintWrapper] = []
    
    var mode: InstallMode = .add
    
    func activeConstraints() {
        switch mode {
            case .add:
                add()
            case .update:
                update()
            case .remake:
                remake()
        }
    }
    
    func remake() {
        NSLayoutConstraint.deactivate(constraints.map{$0.constraint})
        constraints.removeAll()
        add()
        mode = .add
    }
    
    func update() {
        let constraintsSet = Set(constraints)
        
        let updateConstraintsSet = Set(tempConstraints)
        
        let intersection = updateConstraintsSet.intersection(constraintsSet)
        
        let oldIntersection = constraintsSet.intersection(updateConstraintsSet)
        
//        intersection.forEach { c  in
//            oldIntersection.filter {$0 == c}.forEach {
//                $0.constraint.constant = c.constraint.constant
//                $0.constraint.priority = c.constraint.priority
//            }
//        }
        
        let oldByKey = Dictionary(
            oldIntersection.map { ($0, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        var multipliers: [_ConstraintWrapper] = []
        for c in intersection {
            guard let old = oldByKey[c] else { continue }
            old.constraint.constant = c.constraint.constant
            old.constraint.priority = c.constraint.priority
            c.constraint.identifier = old.constraint.identifier
            if old.constraint.multiplier != c.constraint.multiplier {
                // 新约束没传 id 时沿用旧约束的 identifier，否则替换后 constraints(withID:) 查不到
                old.constraint.isActive = false
                multipliers.append(c)
                c.constraint.isActive = true
                if let idx = constraints.firstIndex(where: { $0.constraint === old.constraint }) {      constraints.remove(at: idx)
                }
            }
        }
        
       
        
        ///新增的约束
        let addCons = updateConstraintsSet.subtracting(constraintsSet)
        constraints.append(contentsOf: addCons)
        constraints.append(contentsOf: multipliers)
        
        NSLayoutConstraint.activate(addCons.map {$0.constraint})
        
        tempConstraints.removeAll()
        
        mode = .add
    }
    
    func add() {
        let arr = tempConstraints.filter {
            !$0.constraint.isActive
        }
        if !arr.isEmpty {
            constraints.append(contentsOf: arr)
            NSLayoutConstraint.activate(arr.map{$0.constraint})
        }
        tempConstraints.removeAll()
    }
    
    func clear() {
        NSLayoutConstraint.deactivate(constraints.map{$0.constraint})
        NSLayoutConstraint.deactivate(tempConstraints.map{$0.constraint})
        tempConstraints.removeAll()
        constraints.removeAll()
    }
}

/// ZStackView 的内容区锚点：全部返回 layoutMarginsGuide 对应的锚点
/// 注意：不能直接 override topAnchor 等系统锚点，layoutMarginsGuide 自身是约束到这些锚点上的，覆盖后会自引用失效
private extension ZStackView {
    var contentTopAnchor:      NSLayoutYAxisAnchor { layoutMarginsGuide.topAnchor }
    var contentBottomAnchor:   NSLayoutYAxisAnchor { layoutMarginsGuide.bottomAnchor }
    var contentLeadingAnchor:  NSLayoutXAxisAnchor { layoutMarginsGuide.leadingAnchor }
    var contentTrailingAnchor: NSLayoutXAxisAnchor { layoutMarginsGuide.trailingAnchor }
    var contentLeftAnchor:     NSLayoutXAxisAnchor { layoutMarginsGuide.leftAnchor }
    var contentRightAnchor:    NSLayoutXAxisAnchor { layoutMarginsGuide.rightAnchor }
    var contentCenterXAnchor:  NSLayoutXAxisAnchor { layoutMarginsGuide.centerXAnchor }
    var contentCenterYAnchor:  NSLayoutYAxisAnchor { layoutMarginsGuide.centerYAnchor }
    var contentWidthAnchor:    NSLayoutDimension   { layoutMarginsGuide.widthAnchor }
    var contentHeightAnchor:   NSLayoutDimension   { layoutMarginsGuide.heightAnchor }

    // Safe Area Anchors
    var contentSafeTopAnchor:      NSLayoutYAxisAnchor { safeAreaLayoutGuide.topAnchor }
    var contentSafeBottomAnchor:   NSLayoutYAxisAnchor { safeAreaLayoutGuide.bottomAnchor }
    var contentSafeLeadingAnchor:  NSLayoutXAxisAnchor { safeAreaLayoutGuide.leadingAnchor }
    var contentSafeTrailingAnchor: NSLayoutXAxisAnchor { safeAreaLayoutGuide.trailingAnchor }
    var contentSafeLeftAnchor:     NSLayoutXAxisAnchor { safeAreaLayoutGuide.leftAnchor }
    var contentSafeRightAnchor:    NSLayoutXAxisAnchor { safeAreaLayoutGuide.rightAnchor }

    // Layout Margins Anchors
    var contentMarginTopAnchor:      NSLayoutYAxisAnchor { layoutMarginsGuide.topAnchor }
    var contentMarginBottomAnchor:   NSLayoutYAxisAnchor { layoutMarginsGuide.bottomAnchor }
    var contentMarginLeadingAnchor:  NSLayoutXAxisAnchor { layoutMarginsGuide.leadingAnchor }
    var contentMarginTrailingAnchor: NSLayoutXAxisAnchor { layoutMarginsGuide.trailingAnchor }
    var contentMarginLeftAnchor:     NSLayoutXAxisAnchor { layoutMarginsGuide.leftAnchor }
    var contentMarginRightAnchor:    NSLayoutXAxisAnchor { layoutMarginsGuide.rightAnchor }
}

/// LayoutBox 相对父视图布局时使用：父视图是 ZStackView 时取 layoutMarginsGuide 锚点，否则取自身锚点
private extension UIView {
    var boxTopAnchor: NSLayoutYAxisAnchor {
        (self as? ZStackView)?.contentTopAnchor ?? topAnchor
    }
    var boxBottomAnchor: NSLayoutYAxisAnchor {
        (self as? ZStackView)?.contentBottomAnchor ?? bottomAnchor
    }
    var boxLeadingAnchor: NSLayoutXAxisAnchor {
        (self as? ZStackView)?.contentLeadingAnchor ?? leadingAnchor
    }
    var boxTrailingAnchor: NSLayoutXAxisAnchor {
        (self as? ZStackView)?.contentTrailingAnchor ?? trailingAnchor
    }
    var boxLeftAnchor: NSLayoutXAxisAnchor {
        (self as? ZStackView)?.contentLeftAnchor ?? leftAnchor
    }
    var boxRightAnchor: NSLayoutXAxisAnchor {
        (self as? ZStackView)?.contentRightAnchor ?? rightAnchor
    }
    var boxCenterXAnchor: NSLayoutXAxisAnchor {
        (self as? ZStackView)?.contentCenterXAnchor ?? centerXAnchor
    }
    var boxCenterYAnchor: NSLayoutYAxisAnchor {
        (self as? ZStackView)?.contentCenterYAnchor ?? centerYAnchor
    }

    // Safe Area Anchors
    var boxSafeTopAnchor: NSLayoutYAxisAnchor {
        safeAreaLayoutGuide.topAnchor
    }
    var boxSafeBottomAnchor: NSLayoutYAxisAnchor {
        safeAreaLayoutGuide.bottomAnchor
    }
    var boxSafeLeadingAnchor: NSLayoutXAxisAnchor {
        safeAreaLayoutGuide.leadingAnchor
    }
    var boxSafeTrailingAnchor: NSLayoutXAxisAnchor {
        safeAreaLayoutGuide.trailingAnchor
    }
    var boxSafeLeftAnchor: NSLayoutXAxisAnchor {
        safeAreaLayoutGuide.leftAnchor
    }
    var boxSafeRightAnchor: NSLayoutXAxisAnchor {
        safeAreaLayoutGuide.rightAnchor
    }

    // Layout Margins Anchors
    var boxMarginTopAnchor: NSLayoutYAxisAnchor {
        layoutMarginsGuide.topAnchor
    }
    var boxMarginBottomAnchor: NSLayoutYAxisAnchor {
        layoutMarginsGuide.bottomAnchor
    }
    var boxMarginLeadingAnchor: NSLayoutXAxisAnchor {
        layoutMarginsGuide.leadingAnchor
    }
    var boxMarginTrailingAnchor: NSLayoutXAxisAnchor {
        layoutMarginsGuide.trailingAnchor
    }
    var boxMarginLeftAnchor: NSLayoutXAxisAnchor {
        layoutMarginsGuide.leftAnchor
    }
    var boxMarginRightAnchor: NSLayoutXAxisAnchor {
        layoutMarginsGuide.rightAnchor
    }
}



@objc(ZLLayout)
public class LayoutBox: NSObject {

    class PendingOperation {
        let operation: (LayoutBox, UIView) -> Void
        var id: String?
        var priority: UILayoutPriority?
        var constraintRef: AutoreleasingUnsafeMutablePointer<NSLayoutConstraint>?
        var constraintCallback: ((NSLayoutConstraint) -> Void)?
        init(
            _ operation: @escaping (LayoutBox, UIView) -> Void,
            id: String? = nil,
            priority: UILayoutPriority? = nil,
            constraintRef: AutoreleasingUnsafeMutablePointer<NSLayoutConstraint>? = nil
        ) {
            self.operation = operation
            self.id = id
            self.priority = priority
            self.constraintRef = constraintRef
        }
    }

    @objc
    public weak var view: UIView?

    public func view<T: UIView>(as type: T.Type) -> T? {
        return view as? T
    }




    lazy private var consStorge: ConstraintStorage = {
        let storage = self.view?.consStorge ?? ConstraintStorage()
        return storage
    }()

    override public init() {
        super.init()
        _ = UIView._zlSwizzleOnce
    }

    /// 依赖 superview 但调用时 view 还没有 superview 的约束，暂存到加入父视图后再生成
    private var pendingSuperviewOps: [PendingOperation] = []

    private var latestPendingSuperviewOps = false

    /// 全局开关：相对父视图的约束（top/leading/edges/widthRatio…）必须先 addSubview 再设置，否则直接崩溃（Debug 与 Release 均崩溃）
    /// 默认 false：没有父视图时暂存，加入父视图后再生成
    @objc public static var strict = false

    /// 单个 box 覆盖全局开关，nil 表示跟随 LayoutBox.strict
    private var strictOverride: Bool?

    /// 当前 box 相对父视图的约束是否必须先添加父视图，覆盖全局开关 LayoutBox.strict
    @discardableResult
    public func strict(_ enabled: Bool = true) -> Self {
        strictOverride = enabled
        return self
    }



    /// 有 superview 立即执行，否则暂存；开启 strict 时没有 superview 直接崩溃
    private func withSuperview(_ method: String = #function, _ op: @escaping (LayoutBox, UIView) -> Void) -> Self {
        if let superview = view?.superview {
            op(self, superview)
        } else {
            if let view = view, strictOverride ?? LayoutBox.strict {
                fatalError("LayoutBox.\(method)：\(type(of: view)) 还没有添加到父视图，已开启 strict，请先 addSubview 再设置相对父视图的约束")
            }
            // 使用 [weak self] 避免循环引用
            let weakOp: (LayoutBox, UIView) -> Void = { [weak self] box, superview in
                if let self = self {
                    op(self, superview)
                }
            }
            pendingSuperviewOps.append(PendingOperation(weakOp))
            latestPendingSuperviewOps = true
            // 标记需要更新约束，加入父视图后的 updateConstraints 中统一补上
            view?.setNeedsUpdateConstraints()
        }
        return self
    }

    /// 是否有等待 superview 的约束
   fileprivate var hasPendingSuperviewConstraints: Bool { !pendingSuperviewOps.isEmpty }

    /// view 加入父视图后调用：生成之前暂存的相对 superview 的约束
   fileprivate func applyPendingSuperviewConstraints() {
        guard let superview = view?.superview, !pendingSuperviewOps.isEmpty else { return }
        let ops = pendingSuperviewOps
        pendingSuperviewOps.removeAll()
        ops.forEach { op in
            op.operation(self, superview)
            if let latestConstraint = latestConstraint {
                if let id = op.id {
                    latestConstraint.identifier = id
                }
                if let priority = op.priority {
                    latestConstraint.priority = priority
                }
                if let constraintRef = op.constraintRef {
                    constraintRef.pointee = latestConstraint
                }
                op.constraintCallback?(latestConstraint)
            }
        }
    }
    
    
    
    private func addConstraint(_ constraint: NSLayoutConstraint?,id: String? = nil) {

        guard let constraint = constraint else { return }
        latestPendingSuperviewOps = false
        if let id = id {
            constraint.identifier = id
        }
        
        if let view = self.view, view.translatesAutoresizingMaskIntoConstraints {
            view.translatesAutoresizingMaskIntoConstraints = false
        }
        //        constraint.isActive = true
        consStorge.tempConstraints.append(_ConstraintWrapper(constraint))
        //        constraintsArray.add(constraint)
        if let view = view {
            view.setNeedsUpdateConstraints()
        }
    }
    
    // MARK: - Public API
    
    
    
    @discardableResult
    public func centerX(_ x: NumberConvertible = 0,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.centerXTo(sv.boxCenterXAnchor, offset: x, id: id) }
    }
    
    @discardableResult
    public func centerXTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.centerXAnchor.constraint(equalTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    @discardableResult
    public func centerXGreaterThanOrTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.centerXAnchor.constraint(greaterThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    @discardableResult
    public func centerXLessThanOrTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.centerXAnchor.constraint(lessThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    // MARK: - CenterY
    
    @discardableResult
    public func centerY(_ y: NumberConvertible = 0,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.centerYTo(sv.boxCenterYAnchor, offset: y, id: id) }
    }
    
    @discardableResult
    public func centerYTo(_ anchor: NSLayoutYAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.centerYAnchor.constraint(equalTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    @discardableResult
    public func centerYGreaterThanOrTo(_ anchor: NSLayoutYAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.centerYAnchor.constraint(greaterThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    @discardableResult
    public func centerYLessThanOrTo(_ anchor: NSLayoutYAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.centerYAnchor.constraint(lessThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    // MARK: - Center
    
    @discardableResult
    public func center() -> Self {
        return centerX(0).centerY(0)
    }
    
    @discardableResult
    public func centerOffset(x: NumberConvertible, y: NumberConvertible) -> Self {
        return centerX(x).centerY(y)
    }
    
    // MARK: - Top
    
    @discardableResult
    public func top(_ top: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.topTo(sv.boxTopAnchor, offset: top, id: id) }
    }
    
    @discardableResult
    public func topTo(_ anchor: NSLayoutYAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.topAnchor.constraint(equalTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    @discardableResult
    public func topGreaterThanOrTo(_ anchor: NSLayoutYAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.topAnchor.constraint(greaterThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    @discardableResult
    public func topLessThanOrTo(_ anchor: NSLayoutYAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.topAnchor.constraint(lessThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    // MARK: - Leading
    
    @discardableResult
    public func leading(_ leading: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.leadingTo(sv.boxLeadingAnchor, offset: leading, id: id) }
    }
    
    @discardableResult
    public func leadingTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.leadingAnchor.constraint(equalTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }

    @discardableResult
    public func leadingGreaterThanOrTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.leadingAnchor.constraint(greaterThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    @discardableResult
    public func leadingLessThanOrTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.leadingAnchor.constraint(lessThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    // MARK: - Bottom
    
    @discardableResult
    public func bottom(_ bottom: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.bottomTo(sv.boxBottomAnchor, offset: bottom, id: id) }
    }
    
    @discardableResult
    public func bottomTo(_ anchor: NSLayoutYAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.bottomAnchor.constraint(equalTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    @discardableResult
    public func bottomGreaterThanOrTo(_ anchor: NSLayoutYAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.bottomAnchor.constraint(greaterThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    @discardableResult
    public func bottomLessThanOrTo(_ anchor: NSLayoutYAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.bottomAnchor.constraint(lessThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }
    
    // MARK: - Trailing

    @discardableResult
    public func trailing(_ trailing: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.trailingTo(sv.boxTrailingAnchor, offset: trailing, id: id) }
    }

    @discardableResult
    public func trailingTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.trailingAnchor.constraint(equalTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }

    @discardableResult
    public func trailingGreaterThanOrTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.trailingAnchor.constraint(greaterThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }

    @discardableResult
    public func trailingLessThanOrTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.trailingAnchor.constraint(lessThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }

    // MARK: - Left

    @discardableResult
    public func left(_ left: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.leftTo(sv.boxLeftAnchor, offset: left, id: id) }
    }

    @discardableResult
    public func leftTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.leftAnchor.constraint(equalTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }

    @discardableResult
    public func leftGreaterThanOrTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.leftAnchor.constraint(greaterThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }

    @discardableResult
    public func leftLessThanOrTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.leftAnchor.constraint(lessThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }

    // MARK: - Right

    @discardableResult
    public func right(_ right: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.rightTo(sv.boxRightAnchor, offset: right, id: id) }
    }

    @discardableResult
    public func rightTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.rightAnchor.constraint(equalTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }

    @discardableResult
    public func rightGreaterThanOrTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.rightAnchor.constraint(greaterThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }

    @discardableResult
    public func rightLessThanOrTo(_ anchor: NSLayoutXAxisAnchor, offset: NumberConvertible = 0,id: String? = nil) -> Self {
        addConstraint(view?.rightAnchor.constraint(lessThanOrEqualTo: anchor, constant: offset.cgFloat),id: id)
        return self
    }

    // MARK: - Safe Area

    @discardableResult
    public func safeTop(_ top: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.topTo(sv.boxSafeTopAnchor, offset: top, id: id) }
    }

    @discardableResult
    public func safeBottom(_ bottom: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.bottomTo(sv.boxSafeBottomAnchor, offset: bottom, id: id) }
    }

    @discardableResult
    public func safeLeading(_ leading: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.leadingTo(sv.boxSafeLeadingAnchor, offset: leading, id: id) }
    }

    @discardableResult
    public func safeTrailing(_ trailing: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.trailingTo(sv.boxSafeTrailingAnchor, offset: trailing, id: id) }
    }

    // MARK: - Layout Margins

    @discardableResult
    public func marginTop(_ top: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.topTo(sv.boxMarginTopAnchor, offset: top, id: id) }
    }

    @discardableResult
    public func marginBottom(_ bottom: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.bottomTo(sv.boxMarginBottomAnchor, offset: bottom, id: id) }
    }

    @discardableResult
    public func marginLeading(_ leading: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.leadingTo(sv.boxMarginLeadingAnchor, offset: leading, id: id) }
    }

    @discardableResult
    public func marginTrailing(_ trailing: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.trailingTo(sv.boxMarginTrailingAnchor, offset: trailing, id: id) }
    }

    // MARK: - Safe Left/Right

    @discardableResult
    public func safeLeft(_ left: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.leftTo(sv.boxSafeLeftAnchor, offset: left, id: id) }
    }

    @discardableResult
    public func safeRight(_ right: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.rightTo(sv.boxSafeRightAnchor, offset: right, id: id) }
    }

    // MARK: - Margin Left/Right

    @discardableResult
    public func marginLeft(_ left: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.leftTo(sv.boxMarginLeftAnchor, offset: left, id: id) }
    }

    @discardableResult
    public func marginRight(_ right: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box, sv in box.rightTo(sv.boxMarginRightAnchor, offset: right, id: id) }
    }

    // MARK: - Height
    
    /// 设置高度
    @discardableResult
    public func height(_ height: NumberConvertible,id: String? = nil) -> Self {
        addConstraint(view?.heightAnchor.constraint(equalToConstant: height.cgFloat),id: id)
        return self
    }
    @discardableResult
    public func heightRatio(_ ratio: NumberConvertible,id: String? = nil) -> Self {
        return withSuperview { box , sv  in
            box.addConstraint(box.view?.heightAnchor.constraint(equalTo: sv.heightAnchor, multiplier: ratio.cgFloat),id: id)
        }
    }
    
    /// 设置高度相等
    @discardableResult
    public func heightTo(_ dimension: NSLayoutDimension,id: String? = nil) -> Self {
        addConstraint(view?.heightAnchor.constraint(equalTo: dimension),id: id)
        return self
    }
    
    @discardableResult
    public func minHeight(_ height: NumberConvertible,id: String? = nil) -> Self {
        addConstraint(view?.heightAnchor.constraint(greaterThanOrEqualToConstant: height.cgFloat),id: id)
        return self
    }
    
    @discardableResult
    public func maxHeight(_ height: NumberConvertible,id: String? = nil) -> Self {
        addConstraint(view?.heightAnchor.constraint(lessThanOrEqualToConstant: height.cgFloat),id: id)
        return self
    }
    
    // MARK: - Width
    
    /// 设置宽度
    @discardableResult
    public func width(_ width: NumberConvertible,id: String? = nil) -> Self {
        addConstraint(view?.widthAnchor.constraint(equalToConstant: width.cgFloat),id: id)
        return self
    }
    @discardableResult
    public func widthRatio(_ ratio: NumberConvertible,id: String? = nil) -> Self {
         return withSuperview {box , sv  in
             box.addConstraint(box.view?.widthAnchor.constraint(equalTo: sv.widthAnchor, multiplier: ratio.cgFloat),id: id)
        }
    }
    
    /// 设置宽度相等
    @discardableResult
    public func widthTo(_ dimension: NSLayoutDimension,id: String? = nil) -> Self {
        addConstraint(view?.widthAnchor.constraint(equalTo: dimension),id: id)
        return self
    }
    
    /// 宽高比（width / height）
    @discardableResult
    public func aspectRatio(_ ratio: NumberConvertible,id: String? = nil) -> Self {
        if let view = view {
            addConstraint(view.widthAnchor.constraint(equalTo: view.heightAnchor, multiplier: ratio.cgFloat),id: id)
        }
        return self
    }
    
    
    
    /// 获取最新添加的约束并设置约束标识符
    @discardableResult
    public func id(_ id: String) -> Self {
        if latestPendingSuperviewOps {
            pendingSuperviewOps.last?.id = id
        }else {
            latestConstraint?.identifier = id
        }
        return self
    }

    /// 设置最新添加的约束优先级
    @discardableResult
    public func priority(_ priority: UILayoutPriority) -> Self {
        if latestPendingSuperviewOps {
            pendingSuperviewOps.last?.priority = priority
        }else {
            latestConstraint?.priority = priority
        }
        return self
    }

    /// 赋值最新添加的约束对象到指针
    /// 注意：Swift 中 &属性 传入的是临时缓冲区，只在调用期间有效。依赖 superview 的约束（top/leading/edges…）
    /// 若调用时 view 还没有 superview，约束会延后生成，指针届时已失效、赋值不到，这种情况请用 constraint(_ callback:)
    @discardableResult
    public func constraint(_ ptr:  AutoreleasingUnsafeMutablePointer<NSLayoutConstraint>?) -> Self {
        if let ptr = ptr {
            if latestPendingSuperviewOps {
                pendingSuperviewOps.last?.constraintRef = ptr
            }else {
                if let latestConstraint = latestConstraint {
                    ptr.pointee = latestConstraint
                }
            }
        }
        return self
    }

    /// 通过闭包获取最新添加的约束对象
    /// 约束已生成时立即回调；依赖 superview 且 view 还没有 superview 时，加入父视图、约束生成后再回调
    /// 闭包会被 view 持有到回调为止，引用外部对象请使用 [weak self]
    @discardableResult
    public func constraint(_ callback: @escaping (NSLayoutConstraint) -> Void) -> Self {
        if latestPendingSuperviewOps {
            pendingSuperviewOps.last?.constraintCallback = callback
        }else if let latestConstraint = latestConstraint {
            callback(latestConstraint)
        }
        return self
    }

    ///获取最新添加的约束
    public var latestConstraint: NSLayoutConstraint? {
       let storage = consStorge
        return storage.tempConstraints.last?.constraint ?? storage.constraints.last?.constraint
    }
    
    ///根据id获取约束对象
    public func constraints(withID id: String) -> [NSLayoutConstraint]? {
       var temps = consStorge.tempConstraints.filter {  $0.constraint.identifier == id}
       let cons = consStorge.constraints.filter {  $0.constraint.identifier == id}
       temps.append(contentsOf: cons)
      return temps.map {  $0.constraint}
//        view?.constraints.filter { $0.identifier == id }
    }
    ///根据id删除约束对象
    public func removeConstraints(withID id: String) {
        // 一次性收集要删除的约束，避免 O(n²) 复杂度
        let tempToRemove = consStorge.tempConstraints.filter { $0.constraint.identifier == id }
        let consToRemove = consStorge.constraints.filter { $0.constraint.identifier == id }

        // 一次性停用所有约束
        NSLayoutConstraint.deactivate((tempToRemove + consToRemove).map { $0.constraint })

        // 一次性删除
        consStorge.tempConstraints.removeAll { $0.constraint.identifier == id }
        consStorge.constraints.removeAll { $0.constraint.identifier == id }
    }
    
    @discardableResult
    public func minWidth(_ width: NumberConvertible) -> Self {
        addConstraint(view?.widthAnchor.constraint(greaterThanOrEqualToConstant: width.cgFloat))
        return self
    }
    
    @discardableResult
    public func maxWidth(_ width: NumberConvertible) -> Self {
        addConstraint(view?.widthAnchor.constraint(lessThanOrEqualToConstant: width.cgFloat))
        return self
    }
    
    // MARK: - Size
    
    /// 同时设置宽高
    @discardableResult
    public func size(w: NumberConvertible, h: NumberConvertible) -> Self {
        return self.width(w).height(h)
    }
    
    /// 设置宽高相等
    @discardableResult
    public func square(_ wh: NumberConvertible) -> Self {
        return size(w: wh, h: wh)
    }
    
    // MARK: - Edges
    
    /// 贴紧父视图四边（参数布局）
    @discardableResult
    public func edges(top: NumberConvertible, leading: NumberConvertible, bottom: NumberConvertible, trailing: NumberConvertible) -> Self {
        return withSuperview { box, superview in
            box.addConstraint(box.view?.topAnchor.constraint(equalTo: superview.boxTopAnchor, constant: top.cgFloat))
            box.addConstraint(box.view?.leadingAnchor.constraint(equalTo: superview.boxLeadingAnchor, constant: leading.cgFloat))
            box.addConstraint(box.view?.bottomAnchor.constraint(equalTo: superview.boxBottomAnchor, constant: -bottom.cgFloat))
            box.addConstraint(box.view?.trailingAnchor.constraint(equalTo: superview.boxTrailingAnchor, constant: -trailing.cgFloat))
        }
    }
    
    /// 贴紧父视图四边，参数相同。allEdges(10) 等价于 edges(top:10, leading:10, bottom:10, trailing:10)
    @discardableResult
    public func allEdges(_ inset: NumberConvertible) -> Self {
        return edges(top: inset, leading: inset, bottom: inset, trailing: inset)
    }
    
    /// 贴紧父视图四边布局（全为 0）
    @discardableResult
    public func edgesZero() -> Self {
        return edges(top: 0, leading: 0, bottom: 0, trailing: 0)
    }

    // MARK: - Safe Edges

    /// 贴紧父视图安全区域四边（参数布局）
    @discardableResult
    public func safeEdges(top: NumberConvertible, leading: NumberConvertible, bottom: NumberConvertible, trailing: NumberConvertible) -> Self {
        return withSuperview { box, superview in
            box.addConstraint(box.view?.topAnchor.constraint(equalTo: superview.boxSafeTopAnchor, constant: top.cgFloat))
            box.addConstraint(box.view?.leadingAnchor.constraint(equalTo: superview.boxSafeLeadingAnchor, constant: leading.cgFloat))
            box.addConstraint(box.view?.bottomAnchor.constraint(equalTo: superview.boxSafeBottomAnchor, constant: -bottom.cgFloat))
            box.addConstraint(box.view?.trailingAnchor.constraint(equalTo: superview.boxSafeTrailingAnchor, constant: -trailing.cgFloat))
        }
    }

    /// 贴紧父视图安全区域四边，参数相同
    @discardableResult
    public func safeAllEdges(_ inset: NumberConvertible) -> Self {
        return safeEdges(top: inset, leading: inset, bottom: inset, trailing: inset)
    }

    /// 贴紧父视图安全区域四边（全为 0）
    @discardableResult
    public func safeEdgesZero() -> Self {
        return safeEdges(top: 0, leading: 0, bottom: 0, trailing: 0)
    }

    // MARK: - Safe Horizontal

    /// 水平方向贴紧父视图安全区域（leading + trailing）
    @discardableResult
    public func safeHorizontal(leading: NumberConvertible, trailing: NumberConvertible) -> Self {
        return withSuperview { box, superview in
            box.addConstraint(box.view?.leadingAnchor.constraint(equalTo: superview.boxSafeLeadingAnchor, constant: leading.cgFloat))
            box.addConstraint(box.view?.trailingAnchor.constraint(equalTo: superview.boxSafeTrailingAnchor, constant: -trailing.cgFloat))
        }
    }

    /// 水平方向贴紧父视图安全区域，左右间距相同
    @discardableResult
    public func safeHorizontal(_ inset: NumberConvertible = 0) -> Self {
        return safeHorizontal(leading: inset, trailing: inset)
    }

    // MARK: - Safe Top Horizontal

    /// 贴紧父视图安全区域 top、leading、trailing 三边（上、左、右均相对安全区域）
    @discardableResult
    public func safeTopHorizontal(top: NumberConvertible, leading: NumberConvertible, trailing: NumberConvertible) -> Self {
        return withSuperview { box, superview in
            box.addConstraint(box.view?.topAnchor.constraint(equalTo: superview.boxSafeTopAnchor, constant: top.cgFloat))
            box.addConstraint(box.view?.leadingAnchor.constraint(equalTo: superview.boxSafeLeadingAnchor, constant: leading.cgFloat))
            box.addConstraint(box.view?.trailingAnchor.constraint(equalTo: superview.boxSafeTrailingAnchor, constant: -trailing.cgFloat))
        }
    }

    /// 贴紧父视图安全区域 top、leading、trailing 三边，参数相同
    @discardableResult
    public func safeTopHorizontal(_ inset: NumberConvertible = 0) -> Self {
        return safeTopHorizontal(top: inset, leading: inset, trailing: inset)
    }

    // MARK: - Margin Edges

    /// 贴紧父视图 layoutMargins 四边（参数布局）
    @discardableResult
    public func marginEdges(top: NumberConvertible, leading: NumberConvertible, bottom: NumberConvertible, trailing: NumberConvertible) -> Self {
        return withSuperview { box, superview in
            box.addConstraint(box.view?.topAnchor.constraint(equalTo: superview.boxMarginTopAnchor, constant: top.cgFloat))
            box.addConstraint(box.view?.leadingAnchor.constraint(equalTo: superview.boxMarginLeadingAnchor, constant: leading.cgFloat))
            box.addConstraint(box.view?.bottomAnchor.constraint(equalTo: superview.boxMarginBottomAnchor, constant: -bottom.cgFloat))
            box.addConstraint(box.view?.trailingAnchor.constraint(equalTo: superview.boxMarginTrailingAnchor, constant: -trailing.cgFloat))
        }
    }

    /// 贴紧父视图 layoutMargins 四边，参数相同
    @discardableResult
    public func marginAllEdges(_ inset: NumberConvertible) -> Self {
        return marginEdges(top: inset, leading: inset, bottom: inset, trailing: inset)
    }

    /// 贴紧父视图 layoutMargins 四边（全为 0）
    @discardableResult
    public func marginEdgesZero() -> Self {
        return marginEdges(top: 0, leading: 0, bottom: 0, trailing: 0)
    }

    // MARK: - Margin Horizontal

    /// 水平方向贴紧父视图 layoutMargins（leading + trailing）
    @discardableResult
    public func marginHorizontal(leading: NumberConvertible, trailing: NumberConvertible) -> Self {
        return withSuperview { box, superview in
            box.addConstraint(box.view?.leadingAnchor.constraint(equalTo: superview.boxMarginLeadingAnchor, constant: leading.cgFloat))
            box.addConstraint(box.view?.trailingAnchor.constraint(equalTo: superview.boxMarginTrailingAnchor, constant: -trailing.cgFloat))
        }
    }

    /// 水平方向贴紧父视图 layoutMargins，左右间距相同
    @discardableResult
    public func marginHorizontal(_ inset: NumberConvertible = 0) -> Self {
        return marginHorizontal(leading: inset, trailing: inset)
    }

    // MARK: - Margin Top Horizontal

    /// 贴紧父视图 layoutMargins top、leading、trailing 三边（上、左、右均相对 layoutMargins）
    @discardableResult
    public func marginTopHorizontal(top: NumberConvertible, leading: NumberConvertible, trailing: NumberConvertible) -> Self {
        return withSuperview { box, superview in
            box.addConstraint(box.view?.topAnchor.constraint(equalTo: superview.boxMarginTopAnchor, constant: top.cgFloat))
            box.addConstraint(box.view?.leadingAnchor.constraint(equalTo: superview.boxMarginLeadingAnchor, constant: leading.cgFloat))
            box.addConstraint(box.view?.trailingAnchor.constraint(equalTo: superview.boxMarginTrailingAnchor, constant: -trailing.cgFloat))
        }
    }

    /// 贴紧父视图 layoutMargins top、leading、trailing 三边，参数相同
    @discardableResult
    public func marginTopHorizontal(_ inset: NumberConvertible = 0) -> Self {
        return marginTopHorizontal(top: inset, leading: inset, trailing: inset)
    }

    // MARK: - Hierarchy
    
    /// 添加到父视图，参数是父视图
    @discardableResult
    public func addTo(_ superview: UIView) -> Self {
        if let view = view {
            superview.addSubview(view)
        }
        return self
    }
    
    /// 添加到父视图并贴紧四边，参数是父视图
    @discardableResult
    public func addToFull(_ superview: UIView) -> Self {
        if let view = view {
            superview.addSubview(view)
            edgesZero()
        }
        return self
    }
    
    @discardableResult
    public func addSubview(_ subview: UIView) -> Self {
        view?.addSubview(subview)
        return self
    }
    
    @discardableResult
    public func addSubviewLayout(_ subview: UIView, layout: (LayoutBox) -> Void) -> Self {
        view?.addSubview(subview)
        layout(subview.box)
        return self
    }
    
    ///布局立即生效,cell自动计算高度布局的时候需要立即让约束生效
    public func flush() {
        view?.setNeedsUpdateConstraints()
        view?.updateConstraintsIfNeeded()
    }
    
    
    /// 更新约束,会立即更新
    /// - Returns: <#description#>
    @discardableResult
    public func update() -> Self {
        consStorge.mode = .update
        flush()
        return self
    }
    
    
    /// 删除已有约束 重新添加约束布局,会立即更新
    /// - Returns: <#description#>
    @discardableResult
    public func remake() -> Self {
        consStorge.mode = .remake
        flush()
        return self
    }
    
    
    /// 清除所有布局约束
    @discardableResult
    public func clear() -> Self {
        consStorge.clear()
        return self
    }

}


extension LayoutBox {
    /// ObjC 桥接的锚点判空：ObjC 可能传 nil，Debug 下断言崩溃尽早暴露问题，Release 下忽略本条约束
    fileprivate func objcRequireAnchor<A>(_ anchor: A?, _ method: String = #function, _ make: (A) -> LayoutBox) -> LayoutBox {
        guard let anchor = anchor else {
            assertionFailure("LayoutBox.\(method)：anchor 不能为 nil")
            return self
        }
        return make(anchor)
    }
}


public extension LayoutBox {

    // MARK: - CenterX
    @objc(centerX)
    @available(swift, obsoleted: 1, renamed: "centerX(_:)")
    var centerXObjc: (_ x: CGFloat) -> LayoutBox {
        { x in self.centerX(x) }
    }
    
    @objc(centerXTo)
    @available(swift, obsoleted: 1, renamed: "centerXTo(_:offset:)")
    var centerXToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.centerXTo($0, offset: offset) } }
    }
    
    @objc(centerXGreaterThanOrTo)
    @available(swift, obsoleted: 1, renamed: "centerXGreaterThanOrTo(_:offset:)")
    var centerXGreaterThanOrToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.centerXGreaterThanOrTo($0, offset: offset) } }
    }
    
    @objc(centerXLessThanOrTo)
    @available(swift, obsoleted: 1, renamed: "centerXLessThanOrTo(_:offset:)")
    var centerXLessThanOrToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.centerXLessThanOrTo($0, offset: offset) } }
    }
    
    // MARK: - CenterY
    @objc(centerY)
    @available(swift, obsoleted: 1, renamed: "centerY(_:)")
    var centerYObjc: (_ y: CGFloat) -> LayoutBox {
        { y in self.centerY(y) }
    }
    
    @objc(centerYTo)
    @available(swift, obsoleted: 1, renamed: "centerYTo(_:offset:)")
    var centerYToObjc: (_ anchor: NSLayoutYAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.centerYTo($0, offset: offset) } }
    }
    
    @objc(centerYGreaterThanOrTo)
    @available(swift, obsoleted: 1, renamed: "centerYGreaterThanOrTo(_:offset:)")
    var centerYGreaterThanOrToObjc: (_ anchor: NSLayoutYAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.centerYGreaterThanOrTo($0, offset: offset) } }
    }
    
    @objc(centerYLessThanOrTo)
    @available(swift, obsoleted: 1, renamed: "centerYLessThanOrTo(_:offset:)")
    var centerYLessThanOrToObjc: (_ anchor: NSLayoutYAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.centerYLessThanOrTo($0, offset: offset) } }
    }
    
    // MARK: - Center
    @objc(centerOffset)
    @available(swift, obsoleted: 1, renamed: "centerOffset(x:y:)")
    var centerOffsetObjc: (_ x: CGFloat, _ y: CGFloat) -> LayoutBox {
        { x, y in self.centerOffset(x: x, y: y) }
    }
    
    // MARK: - Top
    @objc(top)
    @available(swift, obsoleted: 1, renamed: "top(_:)")
    var topObjc: (_ top: CGFloat) -> LayoutBox {
        { top in self.top(top) }
    }
    
    @objc(topTo)
    @available(swift, obsoleted: 1, renamed: "topTo(_:offset:)")
    var topToObjc: (_ anchor: NSLayoutYAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.topTo($0, offset: offset) } }
    }
    
    @objc(topGreaterThanOrTo)
    @available(swift, obsoleted: 1, renamed: "topGreaterThanOrTo(_:offset:)")
    var topGreaterThanOrToObjc: (_ anchor: NSLayoutYAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.topGreaterThanOrTo($0, offset: offset) } }
    }
    
    @objc(topLessThanOrTo)
    @available(swift, obsoleted: 1, renamed: "topLessThanOrTo(_:offset:)")
    var topLessThanOrToObjc: (_ anchor: NSLayoutYAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.topLessThanOrTo($0, offset: offset) } }
    }
    
    // MARK: - Leading
    @objc(leading)
    @available(swift, obsoleted: 1, renamed: "leading(_:)")
    var leadingObjc: (_ leading: CGFloat) -> LayoutBox {
        { leading in self.leading(leading) }
    }
    
    @objc(leadingTo)
    @available(swift, obsoleted: 1, renamed: "leadingTo(_:offset:)")
    var leadingToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.leadingTo($0, offset: offset) } }
    }
    
    @objc(leadingGreaterThanOrTo)
    @available(swift, obsoleted: 1, renamed: "leadingGreaterThanOrTo(_:offset:)")
    var leadingGreaterThanOrToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.leadingGreaterThanOrTo($0, offset: offset) } }
    }
    
    @objc(leadingLessThanOrTo)
    @available(swift, obsoleted: 1, renamed: "leadingLessThanOrTo(_:offset:)")
    var leadingLessThanOrToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.leadingLessThanOrTo($0, offset: offset) } }
    }
    
    // MARK: - Bottom
    @objc(bottom)
    @available(swift, obsoleted: 1, renamed: "bottom(_:)")
    var bottomObjc: (_ bottom: CGFloat) -> LayoutBox {
        { bottom in self.bottom(bottom) }
    }
    
    @objc(bottomTo)
    @available(swift, obsoleted: 1, renamed: "bottomTo(_:offset:)")
    var bottomToObjc: (_ anchor: NSLayoutYAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.bottomTo($0, offset: offset) } }
    }
    
    @objc(bottomGreaterThanOrTo)
    @available(swift, obsoleted: 1, renamed: "bottomGreaterThanOrTo(_:offset:)")
    var bottomGreaterThanOrToObjc: (_ anchor: NSLayoutYAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.bottomGreaterThanOrTo($0, offset: offset) } }
    }
    
    @objc(bottomLessThanOrTo)
    @available(swift, obsoleted: 1, renamed: "bottomLessThanOrTo(_:offset:)")
    var bottomLessThanOrToObjc: (_ anchor: NSLayoutYAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.bottomLessThanOrTo($0, offset: offset) } }
    }
    
    // MARK: - Trailing
    @objc(trailing)
    @available(swift, obsoleted: 1, renamed: "trailing(_:)")
    var trailingObjc: (_ trailing: CGFloat) -> LayoutBox {
        { trailing in self.trailing(trailing) }
    }
    
    @objc(trailingTo)
    @available(swift, obsoleted: 1, renamed: "trailingTo(_:offset:)")
    var trailingToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.trailingTo($0, offset: offset) } }
    }
    
    @objc(trailingGreaterThanOrTo)
    @available(swift, obsoleted: 1, renamed: "trailingGreaterThanOrTo(_:offset:)")
    var trailingGreaterThanOrToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.trailingGreaterThanOrTo($0, offset: offset) } }
    }
    
    @objc(trailingLessThanOrTo)
    @available(swift, obsoleted: 1, renamed: "trailingLessThanOrTo(_:offset:)")
    var trailingLessThanOrToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.trailingLessThanOrTo($0, offset: offset) } }
    }

    // MARK: - Left
    @objc(left)
    @available(swift, obsoleted: 1, renamed: "left(_:)")
    var leftObjc: (_ left: CGFloat) -> LayoutBox {
        { left in self.left(left) }
    }

    @objc(leftTo)
    @available(swift, obsoleted: 1, renamed: "leftTo(_:offset:)")
    var leftToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.leftTo($0, offset: offset) } }
    }

    @objc(leftGreaterThanOrTo)
    @available(swift, obsoleted: 1, renamed: "leftGreaterThanOrTo(_:offset:)")
    var leftGreaterThanOrToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.leftGreaterThanOrTo($0, offset: offset) } }
    }

    @objc(leftLessThanOrTo)
    @available(swift, obsoleted: 1, renamed: "leftLessThanOrTo(_:offset:)")
    var leftLessThanOrToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.leftLessThanOrTo($0, offset: offset) } }
    }

    // MARK: - Right
    @objc(right)
    @available(swift, obsoleted: 1, renamed: "right(_:)")
    var rightObjc: (_ right: CGFloat) -> LayoutBox {
        { right in self.right(right) }
    }

    @objc(rightTo)
    @available(swift, obsoleted: 1, renamed: "rightTo(_:offset:)")
    var rightToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.rightTo($0, offset: offset) } }
    }

    @objc(rightGreaterThanOrTo)
    @available(swift, obsoleted: 1, renamed: "rightGreaterThanOrTo(_:offset:)")
    var rightGreaterThanOrToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.rightGreaterThanOrTo($0, offset: offset) } }
    }

    @objc(rightLessThanOrTo)
    @available(swift, obsoleted: 1, renamed: "rightLessThanOrTo(_:offset:)")
    var rightLessThanOrToObjc: (_ anchor: NSLayoutXAxisAnchor?, _ offset: CGFloat) -> LayoutBox {
        { anchor, offset in self.objcRequireAnchor(anchor) { self.rightLessThanOrTo($0, offset: offset) } }
    }

    // MARK: - Safe Area
    @objc(safeTop)
    @available(swift, obsoleted: 1, renamed: "safeTop(_:)")
    var safeTopObjc: (_ top: CGFloat) -> LayoutBox {
        { top in self.safeTop(top) }
    }

    @objc(safeBottom)
    @available(swift, obsoleted: 1, renamed: "safeBottom(_:)")
    var safeBottomObjc: (_ bottom: CGFloat) -> LayoutBox {
        { bottom in self.safeBottom(bottom) }
    }

    @objc(safeLeading)
    @available(swift, obsoleted: 1, renamed: "safeLeading(_:)")
    var safeLeadingObjc: (_ leading: CGFloat) -> LayoutBox {
        { leading in self.safeLeading(leading) }
    }

    @objc(safeTrailing)
    @available(swift, obsoleted: 1, renamed: "safeTrailing(_:)")
    var safeTrailingObjc: (_ trailing: CGFloat) -> LayoutBox {
        { trailing in self.safeTrailing(trailing) }
    }

    // MARK: - Layout Margins
    @objc(marginTop)
    @available(swift, obsoleted: 1, renamed: "marginTop(_:)")
    var marginTopObjc: (_ top: CGFloat) -> LayoutBox {
        { top in self.marginTop(top) }
    }

    @objc(marginBottom)
    @available(swift, obsoleted: 1, renamed: "marginBottom(_:)")
    var marginBottomObjc: (_ bottom: CGFloat) -> LayoutBox {
        { bottom in self.marginBottom(bottom) }
    }

    @objc(marginLeading)
    @available(swift, obsoleted: 1, renamed: "marginLeading(_:)")
    var marginLeadingObjc: (_ leading: CGFloat) -> LayoutBox {
        { leading in self.marginLeading(leading) }
    }

    @objc(marginTrailing)
    @available(swift, obsoleted: 1, renamed: "marginTrailing(_:)")
    var marginTrailingObjc: (_ trailing: CGFloat) -> LayoutBox {
        { trailing in self.marginTrailing(trailing) }
    }

    // MARK: - Safe Left/Right
    @objc(safeLeft)
    @available(swift, obsoleted: 1, renamed: "safeLeft(_:)")
    var safeLeftObjc: (_ left: CGFloat) -> LayoutBox {
        { left in self.safeLeft(left) }
    }

    @objc(safeRight)
    @available(swift, obsoleted: 1, renamed: "safeRight(_:)")
    var safeRightObjc: (_ right: CGFloat) -> LayoutBox {
        { right in self.safeRight(right) }
    }

    // MARK: - Margin Left/Right
    @objc(marginLeft)
    @available(swift, obsoleted: 1, renamed: "marginLeft(_:)")
    var marginLeftObjc: (_ left: CGFloat) -> LayoutBox {
        { left in self.marginLeft(left) }
    }

    @objc(marginRight)
    @available(swift, obsoleted: 1, renamed: "marginRight(_:)")
    var marginRightObjc: (_ right: CGFloat) -> LayoutBox {
        { right in self.marginRight(right) }
    }

    // MARK: - Height
    @objc(height)
    @available(swift, obsoleted: 1, renamed: "height(_:)")
    var heightObjc: (_ height: CGFloat) -> LayoutBox {
        { height in self.height(height) }
    }
    
    @objc(minHeight)
    @available(swift, obsoleted: 1, renamed: "minHeight(_:)")
    var minHeightObjc: (_ height: CGFloat) -> LayoutBox {
        { height in self.minHeight(height) }
    }
    
    @objc(maxHeight)
    @available(swift, obsoleted: 1, renamed: "maxHeight(_:)")
    var maxHeightObjc: (_ height: CGFloat) -> LayoutBox {
        { height in self.maxHeight(height) }
    }
    
    // MARK: - Width
    @objc(width)
    @available(swift, obsoleted: 1, renamed: "width(_:)")
    var widthObjc: (_ width: CGFloat) -> LayoutBox {
        { width in self.width(width) }
    }
    
    @objc(minWidth)
    @available(swift, obsoleted: 1, renamed: "minWidth(_:)")
    var minWidthObjc: (_ width: CGFloat) -> LayoutBox {
        { width in self.minWidth(width) }
    }
    
    @objc(maxWidth)
    @available(swift, obsoleted: 1, renamed: "maxWidth(_:)")
    var maxWidthObjc: (_ width: CGFloat) -> LayoutBox {
        { width in self.maxWidth(width) }
    }
    
    // MARK: - Size
    @objc(size)
    @available(swift, obsoleted: 1, renamed: "size(width:height:)")
    var sizeObjc: (_ width: CGFloat, _ height: CGFloat) -> LayoutBox {
        { width, height in self.size(w: width, h: height) }
    }
    
    @objc(square)
    @available(swift, obsoleted: 1, renamed: "square(_:)")
    var squareObjc: (_ wh: CGFloat) -> LayoutBox {
        { wh in self.square(wh) }
    }
    
    // MARK: - Edges
    @objc(edges)
    @available(swift, obsoleted: 1, renamed: "edges(top:leading:bottom:trailing:)")
    var edgesObjc: (_ top: CGFloat, _ leading: CGFloat, _ bottom: CGFloat, _ trailing: CGFloat) -> LayoutBox {
        { top, leading, bottom, trailing in self.edges(top: top, leading: leading, bottom: bottom, trailing: trailing) }
    }
    
    @objc(allEdges)
    @available(swift, obsoleted: 1, renamed: "allEdges(_:)")
    var allEdgesObjc: (_ inset: CGFloat) -> LayoutBox {
        { inset in self.allEdges(inset) }
    }

    // MARK: - Safe Edges
    @objc(safeEdges)
    @available(swift, obsoleted: 1, renamed: "safeEdges(top:leading:bottom:trailing:)")
    var safeEdgesObjc: (_ top: CGFloat, _ leading: CGFloat, _ bottom: CGFloat, _ trailing: CGFloat) -> LayoutBox {
        { top, leading, bottom, trailing in self.safeEdges(top: top, leading: leading, bottom: bottom, trailing: trailing) }
    }

    @objc(safeAllEdges)
    @available(swift, obsoleted: 1, renamed: "safeAllEdges(_:)")
    var safeAllEdgesObjc: (_ inset: CGFloat) -> LayoutBox {
        { inset in self.safeAllEdges(inset) }
    }

    @objc(safeEdgesZero)
    @available(swift, obsoleted: 1, renamed: "safeEdgesZero()")
    var safeEdgesZeroObjc: () -> LayoutBox {
        { self.safeEdgesZero() }
    }

    // MARK: - Safe Horizontal
    @objc(safeHorizontal)
    @available(swift, obsoleted: 1, renamed: "safeHorizontal(leading:trailing:)")
    var safeHorizontalObjc: (_ leading: CGFloat, _ trailing: CGFloat) -> LayoutBox {
        { leading, trailing in self.safeHorizontal(leading: leading, trailing: trailing) }
    }

    // MARK: - Safe Top Horizontal
    @objc(safeTopHorizontal)
    @available(swift, obsoleted: 1, renamed: "safeTopHorizontal(top:leading:trailing:)")
    var safeTopHorizontalObjc: (_ top: CGFloat, _ leading: CGFloat, _ trailing: CGFloat) -> LayoutBox {
        { top, leading, trailing in self.safeTopHorizontal(top: top, leading: leading, trailing: trailing) }
    }

    // MARK: - Margin Edges
    @objc(marginEdges)
    @available(swift, obsoleted: 1, renamed: "marginEdges(top:leading:bottom:trailing:)")
    var marginEdgesObjc: (_ top: CGFloat, _ leading: CGFloat, _ bottom: CGFloat, _ trailing: CGFloat) -> LayoutBox {
        { top, leading, bottom, trailing in self.marginEdges(top: top, leading: leading, bottom: bottom, trailing: trailing) }
    }

    @objc(marginAllEdges)
    @available(swift, obsoleted: 1, renamed: "marginAllEdges(_:)")
    var marginAllEdgesObjc: (_ inset: CGFloat) -> LayoutBox {
        { inset in self.marginAllEdges(inset) }
    }

    @objc(marginEdgesZero)
    @available(swift, obsoleted: 1, renamed: "marginEdgesZero()")
    var marginEdgesZeroObjc: () -> LayoutBox {
        { self.marginEdgesZero() }
    }

    // MARK: - Margin Horizontal
    @objc(marginHorizontal)
    @available(swift, obsoleted: 1, renamed: "marginHorizontal(leading:trailing:)")
    var marginHorizontalObjc: (_ leading: CGFloat, _ trailing: CGFloat) -> LayoutBox {
        { leading, trailing in self.marginHorizontal(leading: leading, trailing: trailing) }
    }

    // MARK: - Margin Top Horizontal
    @objc(marginTopHorizontal)
    @available(swift, obsoleted: 1, renamed: "marginTopHorizontal(top:leading:trailing:)")
    var marginTopHorizontalObjc: (_ top: CGFloat, _ leading: CGFloat, _ trailing: CGFloat) -> LayoutBox {
        { top, leading, trailing in self.marginTopHorizontal(top: top, leading: leading, trailing: trailing) }
    }

    // MARK: - No-param / non-number methods
    
    @objc(center)
    @available(swift, obsoleted: 1, renamed: "center()")
    var centerObjc: () -> LayoutBox {
        { self.center() }
    }
    
    @objc(edgesZero)
    @available(swift, obsoleted: 1, renamed: "edgesZero()")
    var edgesZeroObjc: () -> LayoutBox {
        { self.edgesZero() }
    }
    
    
    
    @objc(latestConstraint)
    @available(swift, obsoleted: 1, renamed: "latestConstraint()")
    var latestConstraintObjc: () -> NSLayoutConstraint? {
        { self.latestConstraint }
    }

    @objc(id)
    @available(swift, obsoleted: 1, renamed: "id(_:)")
    var idObjc: (_ id: String) -> LayoutBox {
        { id in self.id(id) }
    }

    @objc(priority)
    @available(swift, obsoleted: 1, renamed: "priority(_:)")
    var priorityObjc: (_ priority: UILayoutPriority) -> LayoutBox {
        { priority in self.priority(priority) }
    }

    @objc(constraintRef)
    @available(swift, obsoleted: 1, renamed: "constraint(_:)")
    var constraintRefObjc: (AutoreleasingUnsafeMutablePointer<NSLayoutConstraint>?) -> LayoutBox {
        { ptr in
            if(self.latestPendingSuperviewOps) {
                self.pendingSuperviewOps.last?.constraintRef = ptr
            }else {
                self.constraint(ptr)
            }
            return self
        }
    }

    @objc(constraintCallback)
    @available(swift, obsoleted: 1, renamed: "constraint(_:)")
    var constraintCallbackObjc: (@escaping (NSLayoutConstraint) -> Void) -> LayoutBox {
        { callback in self.constraint(callback) }
    }


    
    @objc(heightTo)
    @available(swift, obsoleted: 1, renamed: "heightTo(_:)")
    var heightToObjc: (_ dimension: NSLayoutDimension?) -> LayoutBox {
        { dimension in self.objcRequireAnchor(dimension) { self.heightTo($0) } }
    }

    @objc(widthTo)
    @available(swift, obsoleted: 1, renamed: "widthTo(_:)")
    var widthToObjc: (_ dimension: NSLayoutDimension?) -> LayoutBox {
        { dimension in self.objcRequireAnchor(dimension) { self.widthTo($0) } }
    }
    
    
    
    @objc(addTo)
    @available(swift, obsoleted: 1, renamed: "addTo(_:)")
    var addToObjc: (_ superview: UIView) -> LayoutBox {
        { superview in self.addTo(superview) }
    }
    
    @objc(addToFull)
    @available(swift, obsoleted: 1, renamed: "addToFull(_:)")
    var addToFullObjc: (_ superview: UIView) -> LayoutBox {
        { superview in self.addToFull(superview) }
    }
    
    @objc(addSubview)
    @available(swift, obsoleted: 1, renamed: "addSubview(_:)")
    var addSubviewObjc: (_ subview: UIView) -> LayoutBox {
        { subview in self.addSubview(subview) }
    }
    
    @objc(addSubviewLayout)
    @available(swift, obsoleted: 1, renamed: "addSubviewLayout(_:layout:)")
    var addSubviewLayoutObjc: (_ subview: UIView, _ layout: (LayoutBox) -> Void) -> LayoutBox {
        { subview, layout in self.addSubviewLayout(subview, layout: layout) }
    }
    
    
    /// 强制刷新约束
    @objc(flush)
    @available(swift, obsoleted: 1, renamed: "flush")
    var flushObjc: LayoutBox {
        self.flush()
        return self
    }
    
    @objc(clear)
    @available(swift, obsoleted: 1, renamed: "clear()")
    var clearObjc: () -> LayoutBox {
        { self.clear() }
    }
    
    
    @objc(update)
    @available(swift, obsoleted: 1, renamed: "update()")
    var updateObjc: () -> LayoutBox {
        { self.update() }
    }
    
    @objc(remake)
    @available(swift, obsoleted: 1, renamed: "remake()")
    var remakeObjc: () -> LayoutBox {
        { self.remake() }
    }

    @objc(strict)
    @available(swift, obsoleted: 1, renamed: "strict(_:)")
    var strictObjc: (_ enabled: Bool) -> LayoutBox {
        { enabled in self.strict(enabled) }
    }


}



// MARK: - UIView Extension

private var zlLayoutKey:      UInt8 = 0
private var zlConstraintsStorgeKey: UInt8 = 0


public extension UIView {
    
    /// 关联的 Layout 对象
    /// box or geo
    @objc
    var box: LayoutBox {
        if let obj = objc_getAssociatedObject(self, &zlLayoutKey) as? LayoutBox {
            return obj
        }
        let layoutObj = LayoutBox()
        layoutObj.view = self
        _ = Unmanaged.passRetained(self).autorelease()
        objc_setAssociatedObject(self, &zlLayoutKey, layoutObj, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return layoutObj
    }
    fileprivate var consStorge: ConstraintStorage {
        if let obj = objc_getAssociatedObject(self, &zlConstraintsStorgeKey) as? ConstraintStorage {
            return obj
        }
        let cons = ConstraintStorage()
        objc_setAssociatedObject(self, &zlConstraintsStorgeKey, cons, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return cons
    }
    
    // MARK: - updateConstraints swizzling
    
    /// 在 +load 等价时机调用一次即可完成 swizzle
    static let _zlSwizzleOnce: Void = {
        let cls = UIView.self
        guard
            let original = class_getInstanceMethod(cls, #selector(updateConstraints)),
            let swizzled = class_getInstanceMethod(cls, #selector(zl_updateConstraints))
        else { return }
        method_exchangeImplementations(original, swizzled)
    }()
    
    @objc private func zl_updateConstraints() {
        // 只读取已有的 LayoutBox，不要用 self.box（会给每个 UIView 都创建一个）
        // 必须在 activeConstraints 之前：补上的约束会进入 tempConstraints，本轮一起激活
        if let box = objc_getAssociatedObject(self, &zlLayoutKey) as? LayoutBox{
            if box.hasPendingSuperviewConstraints {
                box.applyPendingSuperviewConstraints()
            }
            consStorge.activeConstraints()
        }
        zl_updateConstraints()
    }
}
