# 标量 QED

在 CeTZ 中直接调用，添加 theory 与光子类型即可：

```typst
#import "@preview/cetz:0.5.2"
#import "src/feynman.typ": feynman
#cetz.canvas(length: 9mm, {
  feynman(
    ("i", "a"), ("a", "b"),
    ("a", "b", (particle: "photon")),
    ("b", "o"),
    incoming: ("i",), outgoing: ("o",),
    theory: "scalar-qed",
  )
})
```

完整源码：src/sqed-example.typ。tree / 1-loop / 2-loop 图集：output/sqed-demo.pdf（三页），图数据在 src/sqed-cases.typ。

## 物理约定

标量 from/to 表示电荷流，渲染箭头；光子端点顺序无方向意义。incoming/outgoing 是外腿布局角色，不是电荷流方向，反粒子的箭头可以与外腿角色相反。

每个相互作用点必须有一条标量流入、一条流出，加一或两个光子；自环在起点和终点各计一次。只实现最小电磁耦合顶点，未加入独立标量四次自耦合或反项顶点。规则参考：[Quantum Field Theory and the Standard Model, §9.2](https://pierre.ag.gerard.web.ulb.be/textbooks/books/Quantum-Field-Theory-and-the-Standard-Model.pdf)。

图集中的 tadpole 为形式拓扑，渲染成功不代表积分非零。这里不计算振幅、对称因子或 Ward 恒等式，也不声称穷举各阶所有图。

## 几何与边界

光子波浪围绕中心线采样，支持直线、圆弧和旋转椭圆自环，端点振幅归零；particle 与 solid/dashed 线型独立。标量箭头沿中心线切向，并根据电荷流校正方向。

接受 1–6 个内部顶点的连通图：1–2 点沿用左右布局；3–6 点枚举圆周顺序，优先减少内部弦交叉，外腿向外伸出。之后尝试内部光子的有限外侧路由，尊重显式 bend；残留交叉使用透明缺口提示。仍无一般平面嵌入或严格等弧长波长控制。合法拓扑不保证理想外观。输入顺序简写为自动边 ID，平行边分配由书写顺序决定。

新增 9 个复杂 loop / box 压力案例及前后对照见 [STRESS.md](STRESS.md)、output/stress-demo.pdf。测试驱动现在同时复验这些案例。

## 2026-09-08 验证结果

运行 `./scripts/sqed-run.ps1`，Typst CLI 0.15.0、CeTZ 0.5.2。

| 阶数 | 代表案例 | 结果 |
|---|---|---|
| Tree | seagull、标量交换、光子交换 | 3/3 |
| 1-loop | 标量自能、光子真空极化、光子/标量 tadpole、顶点三角形、四光子标量 box | 6/6 |
| 2-loop | 标量/光子 sunset、嵌套标量自能、三价真空图、seagull 真空图 | 5/5 |

正向检查包括：已知圈数、独立内部边计数、端点、波浪端点、顶点电荷流、重复运行一致性、重排后的顶点布局与圈数，以及反写光子端点后的路径一致性。六类非法输入均被拒绝：错误电荷流、缺少光子、过多光子、纯光子顶点、未知粒子、不连通真空分支。

phi4 原有正向测试、旧 demo、CeTZ 直接调用示例、SQED 单图及图集均编译通过。三页 PNG 已逐页目视检查，14 个图无裁切；多顶点图可辨识，但尚未达到通用自动布局的美观保证。新增规则不是用光子线型替换 phi4 的四价检查，而是独立验证 SQED 顶点。
