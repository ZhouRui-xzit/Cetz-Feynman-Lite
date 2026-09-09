# Topology-first phi4 demo

这是独立历史演示；正式库请从 [项目首页](../README.md) 使用根目录 `lib.typ`。文中 `output/` 文件由下列命令在本地生成，不纳入版本控制。

纯 Typst 布局与路由，CeTZ 0.5.2 渲染。已用 Typst 0.15.0 编译验收。

## 使用

以下命令均在 `phi4-demo/` 目录执行。

在 Typst 项目中保留 src/，直接在 CeTZ 画布里调用 `feynman`。可复制的四个完整例子见 `src/cetz-examples.typ`：

```sh
typst compile src/cetz-examples.typ output/cetz-examples.pdf --root .
typst compile tests/check.typ output/check.pdf --root .
```

首次编译需要获取 CeTZ 0.5.2 及其依赖。

```typst
#import "@preview/cetz:0.5.2"
#import "src/feynman.typ": feynman

#cetz.canvas(length: 9mm, {
  feynman(
    ("i", "a"),
    ("a", "b"), ("a", "b"), ("a", "b"),
    ("b", "o"),
    incoming: ("i",), outgoing: ("o",),
  )
})
```

每个元组是一条连线，重复元组表示多条传播子。同名起终点表示自环；只需标出入射和出射端，其余顶点自动视为相互作用点。无需边 ID、顶点声明或显式 layout/render 调用。`feynman` 返回 CeTZ 绘图元素，可与 `scope`、`translate`、`content` 等一起使用。
可用 `style: "dashed"` 设置整图线型，或用元组第三项覆盖单边参数。
简写接口按连线书写顺序分配平行边；需要稳定边 ID 的底层数据接口仍保留在 layout.typ / render.typ 中。
可选几何参数如下（均在边上设置，省略时自动选择）：

- `bend: auto`：普通边的弧高 / 半弦长，取值 `[-1, 1]`。0 为直线，±1 为半圆；正值位于按 ID 排序的起终点方向左侧，反写 from/to 不改变形状。默认单边为 0，双边为 ±0.5，三边为 -1/0/1，四边在 [-1, 1] 等距分配。
- `loop-size: 0.62`：自环沿朝向的半轴，单位由画布的 length 决定；必须为有限正数。
- `loop-aspect: 1`：自环局部宽高比，必须为有限正数；1 为圆，其他值为椭圆。
- `loop-angle: auto`：从顶点指向自环中心的角度，0deg 向右、90deg 向上；默认第一个向上、第二个向下。旋转时接点固定在顶点。

```typst
("a", "b", (bend: 0.65))
("v", "v", (loop-size: 0.8, loop-aspect: 0.6, loop-angle: 65deg))
```

自环使用 loop 参数，不能设置数值 bend；普通边不能设置 loop 参数。显式覆盖可能使传播子重合或与外腿交叉，目前不做自动避让。自环暂支持圆和椭圆，不含水滴形或任意控制点。
output/demo.pdf 第二页提供参数对照；output/demo.png 为第一页，output/demo-1.png / output/demo-2.png 为逐页预览。
路径数据为 line / arc / loop，SQED 外侧路由还可返回 cubic（起点、两个控制点、终点）；arc 保留独立传播子的端点、半径和角度，loop 保留接点、半轴、宽高比和朝向。SQED 结果中的 rerouted 记录改道边 ID，crossings 记录采样中心线的残余交叉；圆周弦评分 circular-crossings 不等于最终路由的交叉数。
role 必须为 interaction/incoming/outgoing；style 为 solid/dashed，省略时为 solid。
from/to 不表示物理箭头。layout 返回 positions、routes、interactions、loops 普通数据。
路径端点以 ID 的字典序规范化，不保证按 from/to 排列；未来箭头渲染应显式处理方向。

## 范围

标量 QED 已作为独立模式接入：见 [SQED.md](SQED.md)，最简源码 `src/sqed-example.typ`，三页图集 `output/sqed-demo.pdf`。以下限制描述原 phi4 模式。

演示接触图、bubble、tadpole、sunset，以及各自虚线版本。
严格检查内部顶点四价、外部顶点一价，自环计两次。
一至两个内部顶点；两个顶点时必须相连，入射外腿集中在左节点，出射外腿集中在右节点。
不支持跨侧外腿排列、三个以上内部顶点、通用块分解、动量、箭头、标签避让。
不把本 demo 的模板调度当成完整自动布局引擎。

## 文件

- `src/`：库模块、演示入口和案例数据。
- `tests/`：Typst 测试断言。
- `scripts/`：Python 与 PowerShell 验收脚本。
- `output/`：PDF、PNG 编译产物及 `stress-before` 历史对照。
- 根目录 Markdown：使用说明、验收规范与结果记录。


- ACCEPTANCE.md：实现前写定的验收规范。
- src/layout.typ：校验、骨架定向、外腿放置、平行边与自环路由，无 CeTZ 依赖。
- src/render.typ：唯一依赖 CeTZ 的模块。
- src/feynman.typ：在 CeTZ 画布中直接调用的简写入口。
- src/cetz-examples.typ / output/cetz-examples.pdf：推荐入门示例，四图直接写在画布中。
- src/examples.typ：四个无坐标输入图。
- src/demo.typ / output/demo.pdf / output/demo.png：演示源码与真实编译产物。
- tests/check.typ：纯 Typst 正向断言。
- scripts/run.py：可选编译验收驱动，含错误输入检查；不是运行时依赖。
- RESULTS.md：验收结果和边界。

完整复验可运行 `python -m pip install typst==0.15.0` 后执行 `python scripts/run.py`。
