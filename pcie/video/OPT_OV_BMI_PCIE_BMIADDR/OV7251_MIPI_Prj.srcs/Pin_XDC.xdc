set_property PACKAGE_PIN Y14 [get_ports clk]
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property BITSTREAM.GENERAL.COMPRESS true [current_design]

set_property PACKAGE_PIN M6 [get_ports PCIe_Rst_n]
set_property IOSTANDARD LVCMOS33 [get_ports PCIe_Rst_n]


set_property IOSTANDARD LVCMOS33 [get_ports clk]
set_property INTERNAL_VREF 0.6 [get_iobanks 34]

set_property PACKAGE_PIN P3 [get_ports SCLK]
set_property IOSTANDARD LVCMOS33 [get_ports SCLK]
set_property PACKAGE_PIN P2 [get_ports CSB_GYRO]
set_property IOSTANDARD LVCMOS33 [get_ports CSB_GYRO]
set_property PACKAGE_PIN R4 [get_ports CSB_ACCEL]
set_property IOSTANDARD LVCMOS33 [get_ports CSB_ACCEL]
set_property PACKAGE_PIN P7 [get_ports SDI]
set_property IOSTANDARD LVCMOS33 [get_ports SDI]
set_property PACKAGE_PIN R7 [get_ports SDO]
set_property IOSTANDARD LVCMOS33 [get_ports SDO]

set_property PULLUP true [get_ports SDI]
set_property PULLUP true [get_ports SDO]


set_property IOSTANDARD HSUL_12 [get_ports MIPI_PHY_clk_lp_n]
set_property IOSTANDARD HSUL_12 [get_ports MIPI_PHY_clk_lp_p]
set_property PACKAGE_PIN L4 [get_ports MIPI_PHY_clk_lp_n]
set_property PACKAGE_PIN L5 [get_ports MIPI_PHY_clk_lp_p]

set_property IOSTANDARD HSUL_12 [get_ports {MIPI_PHY_data_lp_n[0]}]
set_property IOSTANDARD HSUL_12 [get_ports {MIPI_PHY_data_lp_p[0]}]
set_property PACKAGE_PIN J6 [get_ports {MIPI_PHY_data_lp_n[0]}]
set_property PACKAGE_PIN J7 [get_ports {MIPI_PHY_data_lp_p[0]}]

set_property IOSTANDARD LVDS_25 [get_ports MIPI_PHY_clk_hs_p]
set_property IOSTANDARD LVDS_25 [get_ports MIPI_PHY_clk_hs_n]
set_property PACKAGE_PIN T2 [get_ports MIPI_PHY_clk_hs_p]
set_property PACKAGE_PIN T1 [get_ports MIPI_PHY_clk_hs_n]

set_property IOSTANDARD LVDS_25 [get_ports {MIPI_PHY_data_hs_p[0]}]
set_property IOSTANDARD LVDS_25 [get_ports {MIPI_PHY_data_hs_n[0]}]
set_property PACKAGE_PIN N6 [get_ports {MIPI_PHY_data_hs_p[0]}]
set_property PACKAGE_PIN N5 [get_ports {MIPI_PHY_data_hs_n[0]}]



set_property PACKAGE_PIN R5 [get_ports UART_rxd]
set_property PACKAGE_PIN V13 [get_ports UART_txd]
set_property IOSTANDARD LVCMOS33 [get_ports UART_rxd]
set_property IOSTANDARD LVCMOS33 [get_ports UART_txd]
set_property LOC GTPE2_CHANNEL_X0Y0 [get_cells {SOPC_i/xdma_0/inst/SOPC_xdma_0_0_pcie2_to_pcie3_wrapper_i/pcie2_ip_i/inst/inst/gt_top_i/pipe_wrapper_i/pipe_lane[1].gt_wrapper_i/gtp_channel.gtpe2_channel_i}]
set_property PACKAGE_PIN AB7 [get_ports {PCIe_rxn[1]}]
set_property LOC GTPE2_CHANNEL_X0Y1 [get_cells {SOPC_i/xdma_0/inst/SOPC_xdma_0_0_pcie2_to_pcie3_wrapper_i/pcie2_ip_i/inst/inst/gt_top_i/pipe_wrapper_i/pipe_lane[0].gt_wrapper_i/gtp_channel.gtpe2_channel_i}]
set_property PACKAGE_PIN Y8 [get_ports {PCIe_rxn[0]}]
set_property PACKAGE_PIN U9 [get_ports {PCIe_Ref_clk_p[0]}]




set_property C_CLK_INPUT_FREQ_HZ 300000000 [get_debug_cores dbg_hub]
set_property C_ENABLE_CLK_DIVIDER false [get_debug_cores dbg_hub]
set_property C_USER_SCAN_CHAIN 1 [get_debug_cores dbg_hub]
connect_debug_port dbg_hub/clk [get_nets clk_1]
