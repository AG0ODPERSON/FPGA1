`include "defines.v"
module pc_reg(
    input clk,
    input rst,
    input jump_flag_i,                       //跳转标志
    input wire[`InstAddrBus] jump_addr_i,   // 跳转地址
    input wire[`Hold_Flag_Bus] hold_flag_i, // 流水线暂停标志
    input wire jtag_reset_flag_i,           // 复位标志
    output reg[`InstAddrBus] pc_o           // PC指针
    );
    always@(posedge clk or posedge rst)begin
        //复位
        if(rst == `RstEnable || jtag_reset_flag_i == 1'b1)begin
            pc_o <= `CpuResetAddr;
        end
        else if(jump_flag_i == `JumpEnable)begin
            pc_o <= jump_addr_i;
        end
        else if(hold_flag_i >= `Hold_Pc)begin
            pc_o <= pc_o;
        end
        else begin
            pc_o <= pc_o + 4'd4;
        end    
    end
endmodule
