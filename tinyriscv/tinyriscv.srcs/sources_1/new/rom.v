`include "defines.v"
module rom(
    input wire clk,
    input wire rst,
    
    input wire we_i,                    //写使能
    input wire[`MemAddrBus]addr_i,      //读，写地址
    input wire[`MemBus]data_i,          //写入数据
    output reg[`MemBus]data_o           //读出数据
    );
    reg [`MemBus] _rom[0:`MemNum-1];
    
    always@(posedge clk)begin
        if(we_i)begin
            _rom[addr_i[31:2]] <= data_i;
        end
    end
    
    always@(*)begin
        if(rst == 1'b0)begin
            data_o = `ZeroWord;
        end
        else begin
            data_o = _rom[addr_i[31:2]];
        end
    end
    
endmodule
