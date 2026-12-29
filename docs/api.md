# API 参考

[返回项目首页](../README.md) · [布局约束](layout.md)

## 公开入口

`layout.infer` 为布尔值，默认 `true`。在没有手动几何或排序约束时，自动识别由 `fermion` 边连接入射与出射端的主线，以及逐列配对的梯形图。用 `layout: (infer: false)` 关闭推断。参见 [多圈对照示例](../examples/multiloop-auto.typ)。

可选构图约束：`layout: (main-lines: (("i", "a", "b", "o"),), incoming-order: ("i",), outgoing-order: ("o",))`。跨接边可声明 `route: (side: "above", level: 2)`，无需手写坐标或 bend。完整语义、冲突规则和 QED 前后对照见 [LAYOUT.md](layout.md)。

| 接口 | 返回值或用途 |
|---|---|
| `diagram-data(..connections, vertices: (), edges: (), incoming: (), outgoing: (), registry: styles, layout: (:))` | 规范化、布局和采样后的纯数据 |
| `feynman(..args, crossing-gap: 0)` | 图数据参数与 `diagram-data` 相同，返回可在 CeTZ 画布中组合的绘图元素 |
| `draw-diagram(result, crossing-gap: 0)` | 绘制已有 `diagram-data` 结果 |
| `render(result, unit: 9mm, crossing-gap: 0)` | 将已有结果包装为独立 CeTZ 画布 |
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
| `route` | `none` | `(side: "above" / "below", level: 正整数)`，跨接高度层次；不能同时设置 bend/controls 或用于自环 |
| `loop-size` | `0.65` | 自环沿朝向的半轴，必须为正 |
| `loop-aspect` | `1` | 自环横向半轴与纵向半轴之比，必须为正 |
| `loop-angle` | `auto` | 从顶点指向自环中心的角度；0deg 向右，90deg 向上 |
| `label` | `none` | 任意 Typst 内容 |
| `label-at` | `0.5` | 标签沿完整中心路径的归一化弧长位置 |
| `label-offset` | `0.22` | 沿左法线偏移；负值移至右侧 |
| `momentum` | `none` | 独立动量标注字典 |

loop 参数只允许用于自环。自动平行边分配以边 ID 排序；同一对端点的反向边也计入同组。先保留显式 bend/controls，再为自动边分配未占用的路径；没有冲突时保留原有默认弯曲。占用比较使用实际路径中点（至少相隔 0.05 画布单位），所以反向边的 bend 符号相反仍会被识别为同侧；这是一种保守的分配规则，不是任意曲线重合检测。自动自环默认按边 ID 均匀分配朝向，遇到显式朝向占用时尝试其他角度。两条都显式指定的路径允许有意重合。有限候选用尽时会报错，提示调整坐标或路径参数。需要固定构图时显式给出 bend、loop-angle 和顶点位置。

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

样式字段为 `line`、`arrow`、`paint`、`thickness`、`amplitude`、`wavelength`、`gluon-aspect`。全局基础默认值为黑色、0.9pt 线宽、0.085 振幅和 0.42 波长；预设覆盖基础默认值，单边 style 再覆盖预设。

wave 按路径弧长分配整数周期，并在端点渐收。coil 使用整圈加末尾半圈拟合可见边长，不做端点渐收；短边等比缩小半圈。gluon 预设振幅为 0.168，`gluon-aspect` 默认 1.1，控制纵向卷曲幅度与振幅之比（允许非负数）；`wavelength` 是拟合前的目标节距。曲线通过弧长标架映射并采样。double 用两条偏移线在端点汇合；amplitude 控制半间距。此阶段注册的是预设字典，不接受自定义渲染回调。

## 顶点

```typst
(id: "v", at: (0, 0), marker: "blob", size: 0.3,
  fill: luma(85%), stroke: 0.9pt + black,
  label: $V$, label-offset: (0, 0.55))
```

- `id`：非空且唯一。
- `role`：interaction（默认）、incoming、outgoing；只用于默认符号及简单自动布局。
- `at`：`auto` 或二维数值坐标。自动相互作用点按连接关系布局，入射与出射端点分别放在相连内部顶点的左侧和右侧。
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
  label-offset: 0.35,
)
```

默认值为 `direction: "forward"`、`label: none` 和 `label-offset: 0.20`，其余与示例一致。空字典 `(:)` 会画无文字的动量箭头。

**所有 forward、left 和 right 都相对于用户声明的 from→to。** 动量 direction 与传播子 arrow 独立；反转动量方向不会换边。自环 forward 沿路径参数增加的方向（当前椭圆为逆时针）。

at 是完整中心路径的归一化弧长位置，span 是覆盖的路径比例。区间 `at ± span/2` 必须在 `[0, 1]` 内。offset 是箭头到中心路径的正距离，side 决定偏移侧。momentum.label-offset 默认 0.20，可取 auto 或有限非负数。数值表示文字相对箭头进一步向外偏移的画布单位数；示例使用 0.35。它只移动标签，不改变箭头，0 将标签置于箭头路径上。边的 label-offset 仍只控制传播子标签。

使用 `momentum: (label: $k_1$, label-offset: auto)` 可以按实际字号、画布单位和箭头法向计算标签间距。在未额外缩放或旋转的画布上，它将标签框和箭头折线、箭头尖端沿法向分开，保留至少 0.20 个画布单位的中心偏移。只移动标签，保持原有的箭头位置、跨度、侧别和方向。对纯数学标签效果最稳定。

这个选项只检查标签和它自己的动量箭头。嵌套弧线间距不足时，仍需增加画布单位、调整标注位置或改动跨接高度。参见[多圈动量示例](../examples/momentum-loops.typ)。

## 单位和边界

### 可选光子交叉缺口

在 `feynman(...)`、`draw-diagram(...)` 或 `render(...)` 中传入 `crossing-gap: 0.12`，可让下层波浪线在交叉处断开。数值是沿实际波纹折线的缺口半长度，使用画布单位；0 为关闭。参见 [examples/photon-crossings.typ](../examples/photon-crossings.typ) 的前后对照、彩色背景和透明 PNG 示例。

交点检测使用实际绘制的波纹采样线段。先生成完整波纹，再删除局部区间，因此周期和相位不会在断口重新开始。没有背景色描边、遮盖圆或白色补丁。边 ID 字典序较大的线保持连续，显式稳定 ID 下重排输入不会改变上下层次。共享端点的边对、顶点附近区域、带流向箭头的波浪线不参与处理。当前仅处理 wave/wave，不处理其他线型、共线重叠或标签/动量遮挡。

厚线和小夹角可能需要增大 gap；有限采样不保证任意尺度的精确几何。该选项仅影响渲染，`diagram-data` 的中心路径、弧长表及动量定义保持不变。

坐标、符号尺寸、振幅、波长和偏移使用画布单位（`render` 中由 unit 决定，嵌入画布中由 CeTZ length 决定）。线宽使用 Typst 长度，标签使用 Typst 内容。缩放画布单位会改变箭头几何尺寸，不改变文字字号和 pt 线宽。

自动布局是确定性的轻量拓扑布局，示例见 [examples/topology.typ](../examples/topology.typ)：

- 首先尝试[自动识别](layout.md#自动识别)。不符合条件时，基础布局按内部顶点之间的无向邻接关系识别连通分量，忽略自环及平行边的重复次数。
- 链通常按连接顺序横向排列，优先让入射连接靠左、出射连接靠右。如果至少两个内部顶点各自同时连接入射和出射外腿，则改为上下分行，让外腿保持从左到右的散射结构；行距为多外腿展开预留空间。该规则只使用角色和邻接关系，不依赖粒子名称或箭头方向。单环沿圆周排列，因此 triangle 和 box 不再退化成直线。ID 用于确定并列情况下的顺序。
- 分叉、多环等其他结构暂用按 ID 排列的圆周作为初始位置；不保证无边交叉。不同内部连通分量初始横向分开。
- 外腿跟随相连内部顶点，同一顶点同一角色的外腿纵向展开。外部顶点连接多个内部顶点时，以 ID 最小的内部邻点定位，不做物理价数校验。
- 显式 `at` 始终保留。每个分量以 ID 最小的固定内部顶点平移模板，其他固定顶点覆盖各自位置；自动顶点遇到已占用位置时尝试纵向移开。
- 直线直接检查线段距离，曲线按 192 段采样。先用包围盒排除远处顶点，再检测中心路径是否穿过非端点顶点。自动边尝试有限的 bend，自环尝试旋转；显式 bend、controls、loop-angle 不会被覆盖。不能解决时编译报错，指出边 ID 和冲突顶点，并提示设置 `at` 或路径参数。

冲突检查对圆形符号使用半径、cross 使用外接圆、none 保留 0.06 画布单位的中心保护范围。它不检查波纹外缘、线宽、标签或动量，也不保证任意尺度下的精确避碰。需要固定构图时指定坐标和路径；过去允许的显式路径穿过无关顶点现在会报错。

现阶段不提供理论校验、通用交叉缺口、标签/动量自动避让或动量守恒检查。旧 demo 的 SQED 专用路由仍留在旧目录，没有作为通用算法移植。

弧长采用 192 段折线近似，圆形顶点边界用采样与二分求交。极小曲率半径、过大的波幅/动量偏移或过短的箭头区间可能重叠或产生偏移曲线回折；可通过 controls、bend、at/span/offset 调整。此阶段不承诺任意尺度下的精确曲线几何。
