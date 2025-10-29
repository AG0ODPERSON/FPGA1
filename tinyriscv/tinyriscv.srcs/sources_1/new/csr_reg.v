`include "defines.v"
module csr_reg(
    input clk,
    input rst,
    
    //from ex
    input ex_we_i,                      //ex模块写寄存器标志
    input [`MemAddrBus]ex_raddr_i,      //ex模块读寄存器地址
    input [`MemAddrBus]ex_waddr_i,      //ex模块写寄存器地址
    input [`RegBus] ex_data_i,          //ex模块写寄存器数据
    
    //from clint
    input clint_we_i,                      //clint模块写寄存器标志
    input [`MemAddrBus]clint_raddr_i,      //clint模块读寄存器地址
    input [`MemAddrBus]clint_waddr_i,      //clint模块写寄存器地址
    input [`RegBus] clint_data_i,          //clint模块写寄存器数据
    
    output global_int_en_o,                //全局中断使能标志
    
    // to clint
    output reg[`RegBus] clint_data_o,       // clint模块读寄存器数据
    output wire[`RegBus] clint_csr_mtvec,   // mtvec
    output wire[`RegBus] clint_csr_mepc,    // mepc
    output wire[`RegBus] clint_csr_mstatus, // mstatus

    // to ex
    output reg[`RegBus] ex_data_o              // ex模块读寄存器数据
    );
    reg[`DoubleRegBus] cycle;
    reg[`RegBus] mtvec;
    reg[`RegBus] mcause;
    reg[`RegBus] mepc;
    reg[`RegBus] mie;
    reg[`RegBus] mstatus;
    reg[`RegBus] mscratch;

    assign global_int_en_o = (mstatus[3] == 1'b1)? `True: `False;

    assign clint_csr_mtvec = mtvec;
    assign clint_csr_mepc = mepc;
    assign clint_csr_mstatus = mstatus;
    
    //cycle counter
    //复位撤销后就一直计数
    always@(posedge clk)begin
        if(rst == `RstEnable)begin
            cycle <= {`ZeroWord,`ZeroWord};
        end
        else begin
            cycle <= cycle + 1'b1;
        end
    end
    
    //写寄存器操作
    always@(posedge clk)begin
        if(rst == `RstEnable)begin
            mtvec <= `ZeroWord;
            mcause <= `ZeroWord;
            mepc <= `ZeroWord;
            mie <= `ZeroWord;
            mstatus <= `ZeroWord;
            mscratch <= `ZeroWord;
        end
        //ex模块写操作
        else if(ex_we_i == `WriteEnable)begin
            case(ex_waddr_i[11:0])
                `CSR_MTVEC: begin
                    mtvec <= ex_data_i;
                end
                `CSR_MCAUSE: begin
                    mcause <= ex_data_i;
                end
                `CSR_MEPC: begin
                    mepc <= ex_data_i;
                end
                `CSR_MIE: begin
                    mie <= ex_data_i;
                end
                `CSR_MSTATUS: begin
                    mstatus <= ex_data_i;
                end
                `CSR_MSCRATCH: begin
                    mscratch <= ex_data_i;
                end
                default: begin

                end
            endcase
        end
        //clint模块写操作
        else if(clint_we_i == `WriteEnable)begin
            case(clint_waddr_i[11:0])
                `CSR_MTVEC: begin
                        mtvec <= clint_data_i;
                    end
                    `CSR_MCAUSE: begin
                        mcause <= clint_data_i;
                    end
                    `CSR_MEPC: begin
                        mepc <= clint_data_i;
                    end
                    `CSR_MIE: begin
                        mie <= clint_data_i;
                    end
                    `CSR_MSTATUS: begin
                        mstatus <= clint_data_i;
                    end
                    `CSR_MSCRATCH: begin
                        mscratch <= clint_data_i;
                    end
                    default: begin

                    end
            endcase
        end
    end
    //ex模块读寄存器操作
    always@(*)begin
        if(ex_waddr_i[11:0] == ex_raddr_i[11:0])begin
            ex_data_o = ex_data_i;
        end
        else begin
            case(ex_raddr_i[11:0])
                `CSR_CYCLE: begin
                    ex_data_o = cycle[31:0];
                end
                `CSR_CYCLEH: begin
                    ex_data_o = cycle[63:32];
                end
                `CSR_MTVEC: begin
                    ex_data_o = mtvec;
                end
                `CSR_MCAUSE: begin
                    ex_data_o = mcause;
                end
                `CSR_MEPC: begin
                    ex_data_o = mepc;
                end
                `CSR_MIE: begin
                    ex_data_o = mie;
                end
                `CSR_MSTATUS: begin
                    ex_data_o = mstatus;
                end
                `CSR_MSCRATCH: begin
                    ex_data_o = mscratch;
                end
                default: begin
                    ex_data_o = `ZeroWord;
                end
            endcase
        end
    end
    //clint模块读寄存器操作
    always@(*)begin
        if(clint_waddr_i[11:0] == clint_raddr_i[11:0])begin
            clint_data_o = clint_data_i;
        end
        else begin
            case(clint_raddr_i[11:0])
                `CSR_CYCLE: begin
                    clint_data_o = cycle[31:0];
                end
                `CSR_CYCLEH: begin
                    clint_data_o = cycle[63:32];
                end
                `CSR_MTVEC: begin
                    clint_data_o = mtvec;
                end
                `CSR_MCAUSE: begin
                    clint_data_o = mcause;
                end
                `CSR_MEPC: begin
                    clint_data_o = mepc;
                end
                `CSR_MIE: begin
                    clint_data_o = mie;
                end
                `CSR_MSTATUS: begin
                    clint_data_o = mstatus;
                end
                `CSR_MSCRATCH: begin
                    clint_data_o = mscratch;
                end
                default: begin
                    clint_data_o = `ZeroWord;
                end
            endcase
        end
    end
endmodule
