# CeTZ Feynman

基于 CeTZ 0.5.2 的纯 Typst Feynman 绘图库。第一阶段提供统一边数据、可扩展传播子预设、顶点符号、流向箭头和独立动量标注。正式入口为根目录 `lib.typ`，原 `phi4-demo/` 保留为独立历史演示。

## 快速开始

在项目根目录的 Typst 文件中使用：

```typst
#import "@preview/cetz:0.5.2"
#import "lib.typ": feynman

#cetz.canvas(length: 10mm, {
  feynman(
    ("i", "v", (particle: "fermion", momentum: (label: $p$,))),
    ("v", "o", (particle: "fermion", momentum: (label: $p'$,))),
    incoming: ("i",), outgoing: ("o",),
  )
})
```

从其他目录导入时调整相对路径。完整三线顶点示例见 [examples/quickstart.typ](examples/quickstart.typ)，全部功能示例见 [examples/gallery.typ](examples/gallery.typ)。

```powershell
# 以下命令在仓库根目录执行
typst compile examples/quickstart.typ output/quickstart.pdf --root .
typst compile examples/gallery.typ output/gallery.pdf --root .
./scripts/check.ps1
```

运行需要 Typst CLI；首次编译需要本地已有 CeTZ 或允许下载其包依赖。无需 Python。

## 公开入口

| 接口 | 返回值或用途 |
|---|---|
| `diagram-data(..connections, vertices: (), edges: (), incoming: (), outgoing: (), registry: styles)` | 规范化、布局和采样后的纯数据 |
| `feynman(..args)` | 与 `diagram-data` 相同参数，返回可在 CeTZ 画布中组合的绘图元素 |
| `draw-diagram(result)` | 绘制已有 `diagram-data` 结果 |
| `render(result, unit: 9mm)` | 将已有结果包装为独立 CeTZ 画布 |
| `styles` | 内置传播子预设字典 |
| `register-style(registry, name, definition)` | 返回加入新预设的字典，原字典保持不变；重复名称报错 |

`connections` 为位置参数元组，`edges` 为边数组，两者不可混用。未给出顶点时根据边推断顶点；此时可用 `incoming` / `outgoing` 指定角色。显式给出 `vertices` 时，角色写在各顶点上。

`diagram-data` 返回 `vertices`、`edges`、`positions`、`routes`。每条 route 保留规范化的边属性，并增加 `path`、弧长采样 `table` 和可见区间 `start` / `end`。完整路径不受顶点裁剪影响。

## 统一边声明

两种形式可以在 `edges` 中混合使用：

```typst
("a", "b", (id: "electron", particle: "fermion"))
(id: "electron", from: "a", to: "b", particle: "fermion")
```

| 参数 | 默认值 | 含义 |
|---|---|---|
| `id` | 按输入顺序生成 | 非空字符串；重排后仍需稳定引用时显式指定 |
| `from`, `to` | 必填 | 顶点 ID；相同 ID 表示自环 |
| `particle` | `"scalar"` | 样式注册表中的名称 |
| `style` | `(:)` | 对预设的局部覆盖字典 |
| `arrow` | 由预设决定 | `"none"`、`"forward"`、`"backward"`；优先于 style 中的 arrow |
| `bend` | `auto` | `[-1, 1]`；正值向 from→to 的左侧弯，0 为直线，±1 为半圆 |
| `controls` | `none` | 两个绝对控制点，构造三次贝塞尔；不能同时设置 bend 或用于自环 |
| `loop-size` | `0.65` | 自环沿朝向的半轴，必须为正 |
| `loop-aspect` | `1` | 自环横向半轴与纵向半轴之比，必须为正 |
| `loop-angle` | `auto` | 从顶点指向自环中心的角度；0deg 向右，90deg 向上 |
| `label` | `none` | 任意 Typst 内容 |
| `label-at` | `0.5` | 标签沿完整中心路径的归一化弧长位置 |
| `label-offset` | `0.22` | 沿左法线偏移；负值移至右侧 |
| `momentum` | `none` | 独立动量标注字典 |

loop 参数只允许用于自环。自动平行边分配以边 ID 排序；同一对端点的反向边也计入同组。自动自环按边 ID 均匀分配朝向。需要固定构图时显式给出 bend、loop-angle 和顶点位置。

## 传播子注册表

| 预设 | `line` | `arrow` |
|---|---|---|
| scalar | dashed | none |
| fermion | solid | forward |
| photon | wave | none |
| gluon | coil | none |
| ghost | dotted | forward |
| double | double | none |

这些是绘图约定，可局部覆盖，不进行物理粒子或理论校验。实线标量可设置 `style: (line: "solid")`。

```typst
#import "lib.typ": styles, register-style
#let my-styles = register-style(styles, "heavy", (
  line: "double", arrow: "backward", paint: blue,
))
// 在 feynman / diagram-data 中传 registry: my-styles
// 单边 particle: "heavy", style: (paint: red) 保留双线和反向箭头，仅改颜色
```

样式字段为 `line`、`arrow`、`paint`、`thickness`、`amplitude`、`wavelength`。全局基础默认值为黑色、0.9pt 线宽、0.085 振幅和 0.42 波长；预设覆盖基础默认值，单边 style 再覆盖预设。

wave/coil 按路径弧长分配整数周期，并在端点渐收。double 用两条偏移线在端点汇合；amplitude 控制半间距。此阶段注册的是预设字典，不接受自定义渲染回调。

## 顶点

```typst
(id: "v", at: (0, 0), marker: "blob", size: 0.3,
  fill: luma(85%), stroke: 0.9pt + black,
  label: $V$, label-offset: (0, 0.55))
```

- `id`：非空且唯一。
- `role`：interaction（默认）、incoming、outgoing；只用于默认符号及简单自动布局。
- `at`：`auto` 或二维数值坐标。自动相互作用点横向排列，入射与出射端点分别位于左右两侧。
- `marker`：none、dot、cross、circle、blob；interaction 默认 dot，外部角色默认 none。
- `size`：默认 0.09，表示圆半径或 cross 的横/纵半尺寸。
- `fill`：默认 black；circle 始终透明，dot 不画轮廓。
- `stroke`：默认 `0.9pt + black`；用于 circle、blob、cross。
- `label`：默认 none；`label-offset` 默认 `(0, 0.3)`，为相对顶点中心的向量。

dot、circle 和圆形 blob 都会将相连传播子的中心路径裁剪至圆周；自环两端分别裁剪。none 不绘制符号，cross 允许传播子连接到中心。

## 动量与方向

```typst
momentum: (
  label: $p + k$,
  direction: "backward",
  side: "left",
  at: 0.5,
  span: 0.3,
  offset: 0.25,
)
```

上述字段默认值中，direction 实际默认为 `"forward"`，label 为 none，其余与示例一致。空字典 `(:)` 会画无文字的动量箭头。

**所有 forward、left 和 right 都相对于用户声明的 from→to。** 动量 direction 与传播子 arrow 独立；反转动量方向不会换边。自环 forward 沿路径参数增加的方向（当前椭圆为逆时针）。

at 是完整中心路径的归一化弧长位置，span 是覆盖的路径比例。区间 `at ± span/2` 必须在 `[0, 1]` 内。offset 是到中心路径的正距离，side 决定偏移侧。动量箭头沿偏移路径绘制，文字再向外偏移 0.18 个画布单位。

## 单位和边界

坐标、符号尺寸、振幅、波长和偏移使用画布单位（`render` 中由 unit 决定，嵌入画布中由 CeTZ length 决定）。线宽使用 Typst 长度，标签使用 Typst 内容。缩放画布单位会改变箭头几何尺寸，不改变文字字号和 pt 线宽。

第一阶段的自动布局是确定性的简单排列，不保证无交叉；可为部分或全部顶点指定 at。现阶段不提供理论校验、通用交叉缺口、标签/动量自动避让或动量守恒检查。旧 demo 的 SQED 专用路由仍留在旧目录，没有作为通用算法移植。

弧长采用 192 段折线近似，圆形顶点边界用采样与二分求交。极小曲率半径、过大的波幅/动量偏移或过短的箭头区间可能重叠或产生偏移曲线回折；可通过 controls、bend、at/span/offset 调整。此阶段不承诺任意尺度下的精确曲线几何。

## 验收与文件

- [workflow.md](workflow.md)：本次工作清单、逐条验收结果及限制。
- `src/model.typ` / `styles.typ`：统一声明、结构校验和注册表。
- `src/layout.typ` / `geometry.typ` / `paths.typ`：布局、中心路径和弧长几何。
- `src/annotations.typ` / `render.typ`：方向、动量与 CeTZ 绘制。
- `tests/check.typ`：数据、方向、边界、弧长和稳定性断言。
- `scripts/check.ps1`：正向断言、非法输入、示例编译与 PNG 渲染。
- `output/`：实际验收产物。

与旧 demo 的差异：正式库采用 style 字典、显式箭头、独立顶点声明；不接受旧 theory 参数；默认 scalar 为虚线。旧源码继续导入其自己的 src，因此不受新入口影响。
