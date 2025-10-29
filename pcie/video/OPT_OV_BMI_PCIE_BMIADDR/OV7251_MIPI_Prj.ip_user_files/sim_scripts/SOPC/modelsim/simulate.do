onbreak {quit -f}
onerror {quit -f}

vsim -voptargs="+acc" -t 1ps -L xilinx_vip -L xil_defaultlib -L xpm -L axi_infrastructure_v1_1_0 -L axi_vip_v1_1_4 -L processing_system7_vip_v1_0_6 -L lib_cdc_v1_0_2 -L proc_sys_reset_v5_0_13 -L mipi_csi2_rx_ctrl_v1_0_8 -L mipi_dphy_v4_1_2 -L axis_infrastructure_v1_1_0 -L axis_register_slice_v1_1_18 -L axis_dwidth_converter_v1_1_17 -L vfb_v1_0_12 -L axis_subset_converter_v1_1_18 -L lib_pkg_v1_0_2 -L fifo_generator_v13_2_3 -L lib_fifo_v1_0_12 -L blk_mem_gen_v8_4_2 -L lib_bmg_v1_0_11 -L lib_srl_fifo_v1_0_2 -L axi_datamover_v5_1_20 -L axi_vdma_v6_3_6 -L xlconstant_v1_1_5 -L smartconnect_v1_0 -L gigantic_mux -L generic_baseblocks_v2_1_0 -L axi_register_slice_v2_1_18 -L axi_data_fifo_v2_1_17 -L axi_crossbar_v2_1_19 -L fifo_generator_v13_1_4 -L xdma_v4_1_2 -L blk_mem_gen_v8_3_6 -L axi_bram_ctrl_v4_1_0 -L axi_protocol_converter_v2_1_18 -L xilinx_vip -L unisims_ver -L unimacro_ver -L secureip -lib xil_defaultlib xil_defaultlib.SOPC xil_defaultlib.glbl

do {wave.do}

view wave
view structure
view signals

do {SOPC.udo}

run -all

quit -force
