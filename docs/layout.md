# 无坐标构图约束

`diagram-data` 与 `feynman` 接受可选 `layout` 字典。默认空字典保持原有自动布局；约束不依赖粒子名称或线型。

```typst
#import "@preview/cetz:0.5.2"
#import "lib.typ": feynman
#cetz.canvas(length: 8mm, {
  feynman(
    ("i", "a", (particle: "fermion")),
    ("a", "b", (particle: "fermion")),
    ("b", "c", (particle: "fermion")),
    ("c", "d", (particle: "fermion")),
    ("d", "o", (particle: "fermion")),
    ("a", "d", (particle: "photon", route: (side: "above", level: 2))),
    ("b", "c", (particle: "photon", route: (side: "above", level: 1))),
    incoming: ("i",), outgoing: ("o",),
    layout: (
      main-lines: (("i", "a", "b", "c", "d", "o"),),
      incoming-order: ("i",), outgoing-order: ("o",),
    ),
  )
})
```

## 主线

`main-lines` 是顶点 ID 序列的数组，每条序列从左到右横排，多条序列从上到下分行。每条至少两个顶点，相邻点必须有边连接；不同主线暂不允许共享顶点。外部顶点只能是序列首端的 incoming 或末端的 outgoing。

无固定点时最长序列以相邻点 2.2 画布单位展开，其他序列横向覆盖相同宽度；行距 3.2。序列长度相同的对应点会竖直对齐。主线只是几何骨架，不要求费米子线，也不改变边的 from→to 或箭头方向。

同一对相邻主线顶点有多条边时，没有显式 `route` 的边中 ID 最小者优先走直线。其余仍按平行边规则分配；建议明确为跨接边指定 `route`，避免依赖自动 ID。边的显式 `bend` 或 `controls` 仍可覆盖默认直线路径；主线约束只固定顶点关系。

未包含在主线里的内部连通分量，若连接主线，会作为局部结构放在连接点上方。它适用于图集中的真空极化插入，但不是通用的子图优化算法。其余顶点沿用初始自动位置。

## 外腿顺序

`external-gap` 控制自动展开外腿的纵向间距，默认 `2.4` 画布单位，可例如设置 `layout: (external-gap: 3)`。增加间距可以避免 s 道外腿过于扁平。适用于默认布局及约束布局；固定坐标和主线上的外腿仍保持不动，固定锚点之间优先满足顺序与插值，不保证指定间距。

`incoming-order`、`outgoing-order` 分别定义从上到下的完整顺序。非空时必须恰好列出该角色的全部顶点，不能重复。可以不指定主线而单独使用顺序约束。

位于主线的外腿保持在对应行；其他外腿插入剩余顺序位置。外腿顺序与主线行序冲突时会报错，不会打乱主线。希望光子在电子上方，可指定 `outgoing-order: ("photon-out", "electron-out")`。

## 跨接边

单边 `route: (side: "above", level: 2)` 构造三次贝塞尔跨接线；默认 side 为 above，level 为 1，level 必须为正整数。

- above/below 是画布绝对上下方向，与 from→to 无关。
- 路径参数中点相对端点中点的高度为 `±0.85 × level` 画布单位。level 控制几何高度，不是绘制叠放顺序；光子交叉缺口的上下层仍由边 ID 决定。
- 支持不同高度的端点，但两端必须有横向距离。竖直边或自环不能使用此选项。
- `route` 不能与 `bend`、`controls` 同时声明。不同 level 可产生嵌套弧线，但不承诺自动避开其他边或标签。
- 显式跨接路径不会在穿点时被自动换边/换层；发生穿点则报错并指出冲突顶点。

## 固定坐标与错误

`at` 是固定条件，绝不移动。同一主线的固定点必须水平且满足从左到右顺序；多个固定行必须满足上下顺序。其余点在固定点间插值，区间外按默认间距延伸。约束冲突、重复 ID、未知顶点或顶点重叠会明确报错。

当前是可选的规则化约束层，不是完整约束求解器：尚未提供任意水平/竖直组、旋转方向、共享主线顶点、主线间距参数或全局标签避让。外腿间距可用 `external-gap` 调整。

## QED 验收

康普顿 u 道的交错外光子仅靠主线约束会挤在电子线附近，因此案例为 `gin` 和 `gout` 都设置 `route: (side: "below", level: 1)`。这将交叉移至主线下方，保留原有拓扑和外腿顺序；不是通用自动美化规则。

- 运行 `./scripts/check.ps1` 后在本地查看 `output/qed-layout.pdf`（不纳入 Git）。
- [CeTZ 示例](../examples/qed-layout.typ)
- [约束案例数据](../examples/data/qed-constrained.typ)
- [正向断言](../tests/constraints-check.typ)

覆盖现有 3 个树级、4 个一圈、3 个两圈拓扑；验证主线共线与顺序、外腿顺序、跨接高度和方向、圈数、QED 三价结构与费米子流向、无穿点、稳定 ID 重排。另测标量线与固定坐标，证明布局不依赖 QED 粒子样式。统一脚本包含非法约束和原有全套回归。
