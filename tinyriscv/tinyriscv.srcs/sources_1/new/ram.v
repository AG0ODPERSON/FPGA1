`include "defines.v"
module ram(
    input wire clk,
    input wire rst,
    
    input wire we_i,                    //写使能
    input wire[`MemAddrBus]addr_i,      //读，写地址
    input wire[`MemBus]data_i,          //写入数据
    output reg[`MemBus]data_o           //读出数据
    );
    reg [`MemBus] _ram[0:`MemNum-1];
    //同步写入，时序逻辑电路
    always@(posedge clk)begin
        if(we_i == `WriteEnable)begin
            _ram[addr_i[31:2]] <= data_i;//为啥是[31:2],addr_i给的是一个字节一个字节（8bit）的地址，ram一个地址存4个字节
        end
    end
    //异步读出，组合逻辑电路
    always@(*)begin
        if(rst == 1'b0)begin
            data_o = `ZeroWord;
        end
        else begin
            data_o = _ram[addr_i[31:2]];
        end
    end
endmodule
