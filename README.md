# 浙江大学信息与电子工程学院 · 数字系统设计实验

本仓库收录《数字系统设计实验》课程中 **FPGA 数字电路设计** 部分的实验源码、仿真测试平台、引脚约束与实验报告。全部设计基于 Verilog-2001 编写，使用 Xilinx Vivado 综合实现，ModelSim 进行功能仿真，并下载至 ZYNQ 开发板完成上板验证。

> 本仓库为课程作业归档，不包含开发板厂商资料盘、Vivado 工程备份、仿真库等大体量或可再生成的文件，详见 [仓库内容约定](#仓库内容约定)。

---

## 目录

- [开发环境](#开发环境)
- [实验总览](#实验总览)
- [目录结构](#目录结构)
- [快速开始](#快速开始)
- [实验详解](#实验详解)
  - [homework — 流水灯](#homework--流水灯homework)
  - [lab3_IPCore — IP 核与 HDMI 显示](#lab3_ipcore--ip-核与-hdmi-显示lab3_ipcore)
  - [lab5_combination — 组合逻辑与参数化设计](#lab5_combination--组合逻辑与参数化设计lab5_combination)
  - [lab7_timer12s — 12 秒定时器](#lab7_timer12s--12-秒定时器lab7_timer12s)
  - [lab11_button_process_unit — 按键处理单元](#lab11_button_process_unit--按键处理单元lab11_button_process_unit)
  - [lab15 — DDS 正弦波发生器](#lab15--dds-正弦波发生器lab15)
  - [lab19 — 音乐播放器](#lab19--音乐播放器lab19)
- [实验报告](#实验报告)
- [仓库内容约定](#仓库内容约定)
- [已知问题与注意事项](#已知问题与注意事项)

---

## 开发环境

| 项目 | 说明 |
| :--- | :--- |
| HDL | Verilog-2001 |
| 综合实现 | Xilinx Vivado（工程目标器件 `xc7a200tfbg484-1`，Artix-7） |
| 功能仿真 | ModelSim / QuestaSim（另有部分 Vivado Simulator 测试平台） |
| 开发板 | 正点原子 ZYNQ 小系统开发板（系统时钟 100 MHz，`clk` 引脚 `R4`） |
| 实验报告 | XeLaTeX + `ctex` |

> 工程中的 `.xpr` 文件使用 `$PPRDIR` 相对路径引用 `../src` 下的源码，克隆仓库后**无需修改路径**即可直接打开。

---

## 实验总览

| 实验目录 | 内容 | 关键模块 | 验证方式 |
| :--- | :--- | :--- | :--- |
| [homework](#homework--流水灯homework) | 流水灯与可逆计数器 | `FlowingWaterLight` | 仿真 + 上板 |
| [lab3_IPCore](#lab3_ipcore--ip-核与-hdmi-显示lab3_ipcore) | 时钟 IP 核、ROM IP 核与 HDMI/TMDS 显示 | `IPCore` | 仿真 + 上板 |
| [lab5_combination](#lab5_combination--组合逻辑与参数化设计lab5_combination) | 参数化组合逻辑、比较器与最值选择 | `ModeComparator` | 仿真 + 上板 |
| [lab7_timer12s](#lab7_timer12s--12-秒定时器lab7_timer12s) | 12 秒定时器 | `TimerTop` | 仿真 + 上板 |
| [lab11_button_process_unit](#lab11_button_process_unit--按键处理单元lab11_button_process_unit) | 异步输入同步器、按键消抖与边沿检测 | `button_unit` | 仿真 + 上板 |
| [lab15](#lab15--dds-正弦波发生器lab15) | DDS 直接数字频率合成 | `dds` | 仿真 |
| [lab19](#lab19--音乐播放器lab19) | 音乐播放器（DDS + Audio Codec） | `MusicPLayerTop` | 仿真 + 上板 |

---

## 目录结构

各实验目录遵循统一的组织方式：

```
<lab_name>/
├── src/            # 设计源码（*.v）与引脚约束（*.xdc）
├── sim/            # ModelSim 仿真工程与测试平台入口
└── vivado/         # Vivado 工程（*.xpr 与 *.srcs/）
```

```
.
├── homework/                      # 流水灯
├── lab3_IPCore/                   # IP 核与 HDMI 显示
├── lab5_combination/              # 组合逻辑
├── lab7_timer12s/                 # 12 秒定时器
├── lab11_button_process_unit/     # 按键处理单元
├── lab15/                         # DDS 正弦波发生器
├── lab19/                         # 音乐播放器
├── 模版/                          # LaTeX 实验报告模板与成稿
└── .gitignore
```

| 实验 | 顶层模块 | 约束文件 | Vivado 工程 |
| :--- | :--- | :--- | :--- |
| homework | `FlowingWaterLight` | `src/FlowingWaterLight.xdc` | `vivado/project1/FlowingWaterLight.xpr` |
| lab3_IPCore | `IPCore` | `src/IPCore.xdc` | `vivado/IPCore.xpr` |
| lab5_combination | `ModeComparator` | `src/design1.xdc` | `vivado/design1.xpr` |
| lab7_timer12s | `TimerTop` | `vivado/lab7.srcs/constrs_1/new/LAB7.xdc` | `vivado/lab7.xpr` |
| lab11_button_process_unit | `top_button_test` | `vivado/button_press.srcs/constrs_1/new/XDC.xdc` | `vivado/button_press/button_press.xpr` |
| lab15 | `dds` | — | — |
| lab19 | `MusicPLayerTop` | `src/MusicPlayer.xdc` | `vivado/music_player/music_player.xpr` |

---

## 快速开始

### 1. 功能仿真（ModelSim）

```bash
cd lab11_button_process_unit/sim
vsim -do "do button_unit.mpf"   # 或直接在 GUI 中打开 .mpf 工程
```

仿真工程 `work` 库与波形在首次运行时自动生成，不会提交到仓库。

> 仿真模式下，带 `sim` 参数的分频模块会自动切换到小分频比，避免仿真时间过长：
> ```verilog
> button_unit #(.sim(1)) u_dut (...);   // 仿真
> button_unit #(.sim(0)) u_dut (...);   // 上板（真实 100 MHz 分频）
> ```

### 2. 综合与上板（Vivado）

```tcl
open_project lab7_timer12s/vivado/lab7.xpr
launch_runs impl_1 -to_step write_bitstream
wait_on_run impl_1
open_hw_manager
connect_hw_server
open_hw_target
set_property PROGRAM.FILE [get_property DIRECTORY [current_run]]/TimerTop.bit [current_hw_device]
program_hw_devices [current_hw_device]
```

或在 GUI 中直接打开对应 `.xpr`，执行 **Generate Bitstream → Open Hardware Manager → Program Device**。

### 3. 阅读实验报告

```text
模版/output/数字音频发生器实验报告_完善版.pdf
模版/6.3_lab21_音乐播放器的设计实验.pdf
```

---

## 实验详解

### homework — 流水灯（`homework/`）

三级流水灯设计，验证分频、计数与译码的组合。

| 模块 | 功能 |
| :--- | :--- |
| `counter_n` | 模 N 计数器，参数化分频比与位宽 |
| `counter_up_down` | 可逆计数器（`u_d` 控制加/减） |
| `decode` | 3-8 译码器，将计数值转为 LED 显示 |
| `FlowingWaterLight` | 顶层：2 Hz 节拍驱动 LED 循环流动 |

`direction` 信号控制翻转方向，`sim` 参数用于切换仿真/上板的节拍速率。

**测试平台**：`src/FlowingWaterLight_tb.v`

---

### lab3_IPCore — IP 核与 HDMI 显示（`lab3_IPCore/`）

使用 Vivado IP 核生成时钟与图像 ROM，通过 TMDS 编码驱动 HDMI 输出显示一张图片。

| 模块 / IP | 功能 |
| :--- | :--- |
| `DCM_PLL`（IP 核） | 时钟管理 MMCM，生成像素时钟 |
| `PictureROM`（IP 核） | 图像数据 ROM，内容由 `fig/fig.coe` 生成 |
| `IPCore` | 顶层：连接 ROM、时序生成与 TMDS 输出 |
| `syncGenarator` | 生成行/场同步信号 |
| `TMDSencode` | TMDS 8b/10b 编码（封装自 EDF 网表） |

**资源**：`fig/fig.bmp` 为原始图片，`fig/fig.coe` 为转换后的 ROM 初始化文件；`tool/COE3.0.exe`、`tool/RawPlayer.2.2.222.exe` 为图像格式转换工具（未包含在仓库中）。

**测试平台**：`src/IPCore_tb.v`

---

### lab5_combination — 组合逻辑与参数化设计（`lab5_combination/`）

以一个「二选一最值选择器」为主线，逐步搭建并复用了多种参数化组合逻辑单元。

| 模块 | 功能 |
| :--- | :--- |
| `full_adder` | 1 位全加器 |
| `mux_2to1` | 二选一数据选择器 |
| `comp` | 参数化大小比较器（输出 `a>b`、`a==b`） |
| `abs_dif` | 绝对值求差 |
| `ModeComparator` | 顶层：`m=0` 输出 `max(a,b)`，`m=1` 输出 `min(a,b)` |

各子模块均配有独立测试平台（`*_tb.v`），并在 `sim/` 下分别建立了 `full_adder`、`mux2to1`、`comp`、`top1`、`top2` 五个仿真工程。

---

### lab7_timer12s — 12 秒定时器（`lab7_timer12s/`）

按键启动后进入 12 秒倒计时，定时结束点亮告警灯。

| 模块 | 功能 |
| :--- | :--- |
| `rs` | 基本 RS 触发器，用于启动/复位后自锁 |
| `dffre` | 带使能与复位的 D 触发器 |
| `counter_n` | 模 N 计数器，用作 10 Hz / 1 Hz 分频 |
| `timer` | 参数化定时器（`n=12` 秒计数，`done` 输出定时结束脉冲） |
| `TimerTop` | 顶层：分频 + 启动锁存 + 定时器 + 指示 LED |

**端口**：`clk`（100 MHz）、`reset`、`start`、`LED1`（定时中指示）、`LED0`（告警指示）。

**测试平台**：`src/TimerTop_tb.v` 及各子模块测试平台。

---

### lab11_button_process_unit — 按键处理单元（`lab11_button_process_unit/`）

将带机械抖动的异步按键输入，转换为宽度恰好一个时钟周期的干净正脉冲。

| 模块 | 功能 |
| :--- | :--- |
| `synchronizer` | 双锁存器（打两拍）同步器，消除亚稳态 |
| `debouncer` | 10 ms 状态机消抖：`LOW → WAIT_HIGH → HIGH → WAIT_LOW` |
| `edge_detector` | 上升沿检测，`out = in & ~in_d1`，输出单周期脉冲 |
| `button_unit` | 核心模块：串联上述三级，含 `sim` 参数（仿真分频比 32 / 上板分频比 10^5） |
| `top_button_test` | 附加测试电路：单脉冲触发带使能 D 触发器，实现「按一次 LED 翻转一次」 |

**实验要求与设计规范**：见 [`Untitled.md`](lab11_button_process_unit/Untitled.md)（包含模块划分、状态机设计与验收标准）。

**端口（顶层）**：`clk`、`reset`、`btn_F15`（按键，引脚 F15）、`led_T14`（LED，引脚 T14）。

**测试平台**：`src/button_process_unit_tb.v`

---

### lab15 — DDS 正弦波发生器（`lab15/`）

基于直接数字频率合成（DDS）技术生成正弦波，验证相位累加器与查找表方案。

| 模块 | 功能 |
| :--- | :--- |
| `phase_accumulator` | 22 位相位累加器，频率控制字 `k` 决定输出频率 |
| `sine_rom` | 1024 点正弦查找表（由 `src/SineROMGenerator.c` 生成） |
| `address_decoder` | 利用正弦波的半波对称性，由相位高位译码出 ROM 地址 |
| `data_adjuster` | 根据象限调整符号，将半波数据还原为完整正弦 |
| `dds` | 顶层：相位累加 → 地址译码 → 查表 → 象限调整 → 16 位采样输出 |

**输出频率**：`f_out = k × f_clk / 2^22`。`new_sample_ready` 指示新采样数据有效。

本实验仅做仿真验证，`vivado/` 目录为空。

**测试平台**：`src/dds_tb.v`

---

### lab19 — 音乐播放器（`lab19/`）

综合运用 DDS、状态机与 Audio Codec 接口，实现可播放多首曲目的音乐播放器。

| 模块 | 功能 |
| :--- | :--- |
| `mcu` | 主控状态机：`RESET → PAUSE ⇄ PLAY`，`NEXT` 切歌；三个按键输入均经边沿检测 |
| `clk_divider` | 生成音频采样所需的各分频时钟 |
| `song_reader` | 读取乐曲数据并输出音符序列 |
| `song_rom` | 乐曲数据 ROM（音符 + 时值） |
| `frequency_rom` | 音名 → DDS 频率控制字映射表 |
| `note_player` | 按音符时长控制单个音符的播放 |
| `dds` / `phase_accumulator` / `sine_rom` / `address_decoder` / `data_adjuster` | 信号发生链路（复用 lab15） |
| `sync_circuit` | 按键同步与消抖 |
| `AudioInterface` | I2S Audio Codec 接口，输出 `DAC_SDATA` / `BCLK` / `MCLK` / `LRCLK` |

**控制方式**：
- `play_button`（`play_pause`）：播放 / 暂停切换
- `next_button`：切换到下一首

**测试平台**：`src/mcu_tb.v`、`src/note_player_tb.v`、`src/song_reader_tb.v`、`src/sync_circuit_tb.v`、`src/clk_divider_tb.v`、`src/music_player_tb.v`

---

## 实验报告

[`模版/`](模版/) 目录存放课程提供的报告模板与已完成的实验报告（音乐播放器 / 数字音频发生器实验）：

| 文件 | 说明 |
| :--- | :--- |
| [`模版/output/数字音频发生器实验报告_完善版.pdf`](模版/output/) | 补充完善后的报告成稿 |
| [`模版/6.3_lab21_音乐播放器的设计实验.pdf`](模版/6.3_lab21_音乐播放器的设计实验.pdf) | 课程实验指导书 |

报告使用 XeLaTeX + `ctex` 处理中文。报告排版模板（含校徽、封面信息栏与系统框图/状态机图 assets）位于课程提供的 `模版/report/`，其 LaTeX 源文件因包含个人身份信息未纳入版本控制，参见 [仓库内容约定](#仓库内容约定)。

---

## 仓库内容约定

本仓库**只提交可版本化的源码与文档**，以下内容被 [`.gitignore`](.gitignore) 排除：

| 类别 | 排除内容 | 原因 |
| :--- | :--- | :--- |
| 厂商资料盘 | `HDL project/`（开发板原理图、芯片手册、出厂测试工程等） | 约 4 GB 第三方资料，不属本课程作业成果 |
| **个人身份信息** | `模版/report/`（`main.tex` 及其 PDF 成稿、以学号命名的报告） | 含姓名、学号与同组同学姓名，公开仓库不下发 |
| 以学号命名的压缩包 | 各实验目录下的 `<学号>.zip` | 同上，且内容为可再生成的仿真库 |
| Vivado 中间产物 | `*.runs/`、`*.cache/`、`*.hw/`、`*.sim/`、`*.dcp`、`*.bit`、`*.rpt` 等 | 可由源码重新生成 |
| ModelSim 仿真库 | `work/`、`*.qpg`、`*.qtl`、*.cr.mti 等 | 数以千计的中间文件，可由 `vlib` 重新编译 |
| 报告编译中间文件 | `*.aux`、`*.log`、`*.fls`、`*.synctex.gz` 等 | LaTeX 辅助文件 |
| 编辑器 / AI 配置 | `.vscode/`、`.claude/`、`.mcp.json` 等 | 个人环境配置 |
| 第三方工具 | `lab3_IPCore/tool/`（图像转换工具） | 第三方可执行文件 |

> **IP 核说明**：`vivado/<name>.srcs/sources_1/ip/` 下的 `.xci` 与网表已保留，Vivado 打开工程时会自动重新生成 IP 的输出产品。

---

## 已知问题与注意事项

- **`.xpr` 中的绝对路径**：Vivado 工程文件内部记录了创建时的项目绝对路径（仅用于工程自身定位），源文件引用均使用 `$PPRDIR` 相对路径。若打开时提示路径问题，可在 Vivado 中执行 *File → Project → Save Project As…* 重新保存。
- **`homework/vivado/project1/FlowingWaterLight.xpr`** 引用的是早期目录结构下的 `../../modelsim/lab1_2_FlowingWaterLight/src`，与当前的 `homework/src` 不一致，建议新建工程并添加 `homework/src` 下的源文件。`project1/project_1/project_1.xpr` 为另一份可用副本。
- **源码中文注释乱码**：部分早期源文件（如 `homework/src/FlowingWaterLight.v`、`lab11_button_process_unit/src/top_button_test.v`）的注释由 GBK 编码保存，在 UTF-8 环境下显示为乱码。可在编辑器中切换为 GBK（GB2312）编码查看，不影响综合结果。
- **`.mkf` / `.mpf` 工程文件**：ModelSim 工程文件包含本机仿真库映射，跨机器使用时需要在 *Library* 选项卡中重新指定 Vivado 编译库路径。
- **开发板引脚**：各 `.xdc` 中的引脚约束基于正点原子 ZYNQ 小系统开发板，使用其他开发板时需重新分配引脚。

---

## 许可

本仓库内容仅供课程学习与交流参考。`HDL project/` 中的开发板资料版权归正点原子及原厂所有（未包含在本仓库中）。