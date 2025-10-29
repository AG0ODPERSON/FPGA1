//Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2018.3 (win64) Build 2405991 Thu Dec  6 23:38:27 MST 2018
//Date        : Thu Jan 25 15:09:28 2024
//Host        : SUNSHAN running 64-bit major release  (build 9200)
//Command     : generate_target SOPC_wrapper.bd
//Design      : SOPC_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module SOPC_wrapper
   (CSB_ACCEL,
    CSB_GYRO,
    DDR_addr,
    DDR_ba,
    DDR_cas_n,
    DDR_ck_n,
    DDR_ck_p,
    DDR_cke,
    DDR_cs_n,
    DDR_dm,
    DDR_dq,
    DDR_dqs_n,
    DDR_dqs_p,
    DDR_odt,
    DDR_ras_n,
    DDR_reset_n,
    DDR_we_n,
    FIXED_IO_ddr_vrn,
    FIXED_IO_ddr_vrp,
    FIXED_IO_mio,
    FIXED_IO_ps_clk,
    FIXED_IO_ps_porb,
    FIXED_IO_ps_srstb,
    MIPI_PHY_clk_hs_n,
    MIPI_PHY_clk_hs_p,
    MIPI_PHY_clk_lp_n,
    MIPI_PHY_clk_lp_p,
    MIPI_PHY_data_hs_n,
    MIPI_PHY_data_hs_p,
    MIPI_PHY_data_lp_n,
    MIPI_PHY_data_lp_p,
    PCIe_Ref_clk_n,
    PCIe_Ref_clk_p,
    PCIe_Rst_n,
    PCIe_rxn,
    PCIe_rxp,
    PCIe_txn,
    PCIe_txp,
    SCLK,
    SDI,
    SDO,
    UART_rxd,
    UART_txd,
    clk);
  output CSB_ACCEL;
  output CSB_GYRO;
  inout [14:0]DDR_addr;
  inout [2:0]DDR_ba;
  inout DDR_cas_n;
  inout DDR_ck_n;
  inout DDR_ck_p;
  inout DDR_cke;
  inout DDR_cs_n;
  inout [3:0]DDR_dm;
  inout [31:0]DDR_dq;
  inout [3:0]DDR_dqs_n;
  inout [3:0]DDR_dqs_p;
  inout DDR_odt;
  inout DDR_ras_n;
  inout DDR_reset_n;
  inout DDR_we_n;
  inout FIXED_IO_ddr_vrn;
  inout FIXED_IO_ddr_vrp;
  inout [53:0]FIXED_IO_mio;
  inout FIXED_IO_ps_clk;
  inout FIXED_IO_ps_porb;
  inout FIXED_IO_ps_srstb;
  input MIPI_PHY_clk_hs_n;
  input MIPI_PHY_clk_hs_p;
  input MIPI_PHY_clk_lp_n;
  input MIPI_PHY_clk_lp_p;
  input [0:0]MIPI_PHY_data_hs_n;
  input [0:0]MIPI_PHY_data_hs_p;
  input [0:0]MIPI_PHY_data_lp_n;
  input [0:0]MIPI_PHY_data_lp_p;
  input [0:0]PCIe_Ref_clk_n;
  input [0:0]PCIe_Ref_clk_p;
  input PCIe_Rst_n;
  input [1:0]PCIe_rxn;
  input [1:0]PCIe_rxp;
  output [1:0]PCIe_txn;
  output [1:0]PCIe_txp;
  output SCLK;
  input SDI;
  output SDO;
  input UART_rxd;
  output UART_txd;
  input clk;

  wire CSB_ACCEL;
  wire CSB_GYRO;
  wire [14:0]DDR_addr;
  wire [2:0]DDR_ba;
  wire DDR_cas_n;
  wire DDR_ck_n;
  wire DDR_ck_p;
  wire DDR_cke;
  wire DDR_cs_n;
  wire [3:0]DDR_dm;
  wire [31:0]DDR_dq;
  wire [3:0]DDR_dqs_n;
  wire [3:0]DDR_dqs_p;
  wire DDR_odt;
  wire DDR_ras_n;
  wire DDR_reset_n;
  wire DDR_we_n;
  wire FIXED_IO_ddr_vrn;
  wire FIXED_IO_ddr_vrp;
  wire [53:0]FIXED_IO_mio;
  wire FIXED_IO_ps_clk;
  wire FIXED_IO_ps_porb;
  wire FIXED_IO_ps_srstb;
  wire MIPI_PHY_clk_hs_n;
  wire MIPI_PHY_clk_hs_p;
  wire MIPI_PHY_clk_lp_n;
  wire MIPI_PHY_clk_lp_p;
  wire [0:0]MIPI_PHY_data_hs_n;
  wire [0:0]MIPI_PHY_data_hs_p;
  wire [0:0]MIPI_PHY_data_lp_n;
  wire [0:0]MIPI_PHY_data_lp_p;
  wire [0:0]PCIe_Ref_clk_n;
  wire [0:0]PCIe_Ref_clk_p;
  wire PCIe_Rst_n;
  wire [1:0]PCIe_rxn;
  wire [1:0]PCIe_rxp;
  wire [1:0]PCIe_txn;
  wire [1:0]PCIe_txp;
  wire SCLK;
  wire SDI;
  wire SDO;
  wire UART_rxd;
  wire UART_txd;
  wire clk;

  SOPC SOPC_i
       (.CSB_ACCEL(CSB_ACCEL),
        .CSB_GYRO(CSB_GYRO),
        .DDR_addr(DDR_addr),
        .DDR_ba(DDR_ba),
        .DDR_cas_n(DDR_cas_n),
        .DDR_ck_n(DDR_ck_n),
        .DDR_ck_p(DDR_ck_p),
        .DDR_cke(DDR_cke),
        .DDR_cs_n(DDR_cs_n),
        .DDR_dm(DDR_dm),
        .DDR_dq(DDR_dq),
        .DDR_dqs_n(DDR_dqs_n),
        .DDR_dqs_p(DDR_dqs_p),
        .DDR_odt(DDR_odt),
        .DDR_ras_n(DDR_ras_n),
        .DDR_reset_n(DDR_reset_n),
        .DDR_we_n(DDR_we_n),
        .FIXED_IO_ddr_vrn(FIXED_IO_ddr_vrn),
        .FIXED_IO_ddr_vrp(FIXED_IO_ddr_vrp),
        .FIXED_IO_mio(FIXED_IO_mio),
        .FIXED_IO_ps_clk(FIXED_IO_ps_clk),
        .FIXED_IO_ps_porb(FIXED_IO_ps_porb),
        .FIXED_IO_ps_srstb(FIXED_IO_ps_srstb),
        .MIPI_PHY_clk_hs_n(MIPI_PHY_clk_hs_n),
        .MIPI_PHY_clk_hs_p(MIPI_PHY_clk_hs_p),
        .MIPI_PHY_clk_lp_n(MIPI_PHY_clk_lp_n),
        .MIPI_PHY_clk_lp_p(MIPI_PHY_clk_lp_p),
        .MIPI_PHY_data_hs_n(MIPI_PHY_data_hs_n),
        .MIPI_PHY_data_hs_p(MIPI_PHY_data_hs_p),
        .MIPI_PHY_data_lp_n(MIPI_PHY_data_lp_n),
        .MIPI_PHY_data_lp_p(MIPI_PHY_data_lp_p),
        .PCIe_Ref_clk_n(PCIe_Ref_clk_n),
        .PCIe_Ref_clk_p(PCIe_Ref_clk_p),
        .PCIe_Rst_n(PCIe_Rst_n),
        .PCIe_rxn(PCIe_rxn),
        .PCIe_rxp(PCIe_rxp),
        .PCIe_txn(PCIe_txn),
        .PCIe_txp(PCIe_txp),
        .SCLK(SCLK),
        .SDI(SDI),
        .SDO(SDO),
        .UART_rxd(UART_rxd),
        .UART_txd(UART_txd),
        .clk(clk));
endmodule
