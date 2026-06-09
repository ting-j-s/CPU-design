# ============================================================================
# pinout.xdc — XDC 约束文件（模板）
#
# 适配板卡：Xilinx 7-series FPGA 开发板（Basys3 / Nexys4 / Arty 等）
# 使用前请根据你的实际板卡修改引脚号！
# ============================================================================

# ---- 时钟 ----
# 100MHz 系统时钟（以 Basys3 为例，W5 引脚）
# 请根据你的开发板原理图修改引脚名
create_clock -period 10.000 -name sysclk [get_ports clk]
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]

# ---- 复位 ----
# 使用按钮作为复位（以 Basys3 为例，U18 为中心按钮）
set_property PACKAGE_PIN U18 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]

# ---- LED[15:0] ----
# 16 个 LED 输出（以 Basys3 为例）
# 请根据你的开发板 LED 引脚逐项修改
set_property PACKAGE_PIN U16 [get_ports {led[0]}]
set_property PACKAGE_PIN E19 [get_ports {led[1]}]
set_property PACKAGE_PIN U19 [get_ports {led[2]}]
set_property PACKAGE_PIN V19 [get_ports {led[3]}]
set_property PACKAGE_PIN W18 [get_ports {led[4]}]
set_property PACKAGE_PIN U15 [get_ports {led[5]}]
set_property PACKAGE_PIN U14 [get_ports {led[6]}]
set_property PACKAGE_PIN V14 [get_ports {led[7]}]
set_property PACKAGE_PIN V13 [get_ports {led[8]}]
set_property PACKAGE_PIN V3  [get_ports {led[9]}]
set_property PACKAGE_PIN W3  [get_ports {led[10]}]
set_property PACKAGE_PIN U3  [get_ports {led[11]}]
set_property PACKAGE_PIN P3  [get_ports {led[12]}]
set_property PACKAGE_PIN N3  [get_ports {led[13]}]
set_property PACKAGE_PIN P1  [get_ports {led[14]}]
set_property PACKAGE_PIN L1  [get_ports {led[15]}]

set_property IOSTANDARD LVCMOS33 [get_ports {led[*]}]
set_property DRIVE 8 [get_ports {led[*]}]

# ============================================================================
# 如果你使用的不是 Basys3，请按以下步骤获取正确的引脚约束：
#
# 方法 1：在 Vivado 中创建 Block Design 后用 GUI 配置
#   Flow Navigator → Open Synthesized Design → Layout → I/O Planning
#
# 方法 2：从板卡厂商下载 Master XDC 文件
#   - Digilent Basys3:   https://github.com/Digilent/Basys3
#   - Digilent Nexys4:   https://github.com/Digilent/Nexys4DDR
#   - Digilent Arty A7:  https://github.com/Digilent/Arty-A7
#
# 方法 3：查看板卡原理图，手动写出所有引脚对应关系
# ============================================================================
