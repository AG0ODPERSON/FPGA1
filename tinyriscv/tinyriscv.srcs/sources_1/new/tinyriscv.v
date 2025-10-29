`include "defines.v"

//tinyriscv处理器核顶层文件
module tinyriscv(
    input wire clk,
    input wire rst,

    output wire[`MemAddrBus] rib_ex_addr_o,    // 读、写外设的地址
    input wire[`MemBus] rib_ex_data_i,         // 从外设读取的数据
    output wire[`MemBus] rib_ex_data_o,        // 写入外设的数据
    output wire rib_ex_req_o,                  // 访问外设请求
    output wire rib_ex_we_o,                   // 写外设标志

    output wire[`MemAddrBus] rib_pc_addr_o,    // 取指地址
    input wire[`MemBus] rib_pc_data_i,         // 取到的指令内容

    input wire[`RegAddrBus] jtag_reg_addr_i,   // jtag模块读、写寄存器的地址
    input wire[`RegBus] jtag_reg_data_i,       // jtag模块写寄存器数据
    input wire jtag_reg_we_i,                  // jtag模块写寄存器标志
    output wire[`RegBus] jtag_reg_data_o,      // jtag模块读取到的寄存器数据

    input wire rib_hold_flag_i,                // 总线暂停标志
    input wire jtag_halt_flag_i,               // jtag暂停标志
    input wire jtag_reset_flag_i,              // jtag复位PC标志

    input wire[`INT_BUS] int_i                 // 中断信号
    );
    //pc_reg模块输出信号
    wire [`InstAddrBus] pc_pc_o;
    
    //if_id模块输出信号
    wire [`INT_BUS] if_int_flag_o;      //外设中断信号
    wire [`InstBus] if_inst_o;          //指令内容
    wire [`InstAddrBus]if_inst_addr_o;  //指令地址
    
    //id模块输出信号
    //to regs
    wire[`RegAddrBus]id_reg1_raddr_o;//读通用寄存器1地址
    wire[`RegAddrBus]id_reg2_raddr_o;//读通用寄存器2地址
    //to_csr_reg
    wire[`MemAddrBus]id_csr_raddr_o;    // 读CSR寄存器地址
    wire id_csr_we_o;                 // 写CSR寄存器标志
    wire[`RegBus]id_csr_rdata_o;     // CSR寄存器数据
    wire[`MemAddrBus]id_csr_waddr_o;  // 写CSR寄存器地址
    //to ex
    wire[`MemAddrBus]id_op1_o;
    wire[`MemAddrBus]id_op2_o;
    wire[`MemAddrBus]id_op1_jump_o;
    wire[`MemAddrBus]id_op2_jump_o;
    wire[`InstBus]id_inst_o;        // 指令内容
    wire[`InstAddrBus]id_inst_addr_o;// 指令地址
    wire[`RegBus]id_reg1_rdata_o;    // 通用寄存器1数据
    wire[`RegBus]id_reg2_rdata_o;    // 通用寄存器2数据
    wire id_reg_we_o;                // 写通用寄存器标志
    wire[`RegAddrBus]id_reg_waddr_o; // 写通用寄存器地址
    
    //id_ex模块输出信号
    wire[`MemAddrBus] ie_op1_o;
    wire[`MemAddrBus] ie_op2_o;
    wire[`MemAddrBus] ie_op1_jump_o;
    wire[`MemAddrBus] ie_op2_jump_o;
    wire[`InstBus] ie_inst_o;            // 指令内容
    wire[`InstAddrBus] ie_inst_addr_o;   // 指令地址
    wire ie_reg_we_o;                    // 写通用寄存器标志
    wire[`RegAddrBus] ie_reg_waddr_o;    // 写通用寄存器地址
    wire[`RegBus] ie_reg1_rdata_o;       // 通用寄存器1读数据
    wire[`RegBus] ie_reg2_rdata_o;       // 通用寄存器2读数据
    wire ie_csr_we_o;                    // 写CSR寄存器标志
    wire[`MemAddrBus] ie_csr_waddr_o;    // 写CSR寄存器地址
    wire[`RegBus] ie_csr_rdata_o;         // CSR寄存器读数据
    
    //ex模块输出信号
    // to mem
    wire[`MemBus] ex_mem_wdata_o;        // 写内存数据
    wire[`MemAddrBus] ex_mem_raddr_o;    // 读内存地址
    wire[`MemAddrBus] ex_mem_waddr_o;    // 写内存地址
    wire ex_mem_we_o;                   // 是否要写内存
    wire ex_mem_req_o;                  // 请求访问内存标志
    //to regs
    wire [`RegBus] ex_reg_wdata_o;       //写寄存器数据
    wire ex_reg_we_o;                    //是否写通用寄存器
    wire [`RegAddrBus] ex_reg_waddr_o;   //写通用寄存器地址   
    //to csr reg
    wire [`RegBus] ex_csr_wdata_o;       //写csr寄存器数据
    wire ex_csr_we_o;                    //是否写csr寄存器
    wire [`RegAddrBus] ex_csr_waddr_o;   //写csr寄存器地址    
    // to div
    wire ex_div_start_o;                // 开始除法运算标志
    wire [`RegBus] ex_div_dividend_o;     // 被除数
    wire [`RegBus] ex_div_divisor_o;      // 除数
    wire [2:0] ex_div_op_o;               // 具体是哪一条除法指令
    wire [`RegAddrBus] ex_div_reg_waddr_o;// 除法运算结束后要写的寄存器地址
    // to ctrl
    wire ex_hold_flag_o;                // 是否暂停标志
    wire ex_jump_flag_o;                // 是否跳转标志
    wire [`InstAddrBus] ex_jump_addr_o;   // 跳转目的地址
    
    //clint模块输出信号
    // to ctrl
    wire clint_hold_flag_o;                // 流水线暂停标志
    // to csr_reg
    wire clint_we_o;                         // 写CSR寄存器标志
    wire[`MemAddrBus] clint_waddr_o;         // 写CSR寄存器地址
    wire[`MemAddrBus] clint_raddr_o;         // 读CSR寄存器地址
    wire[`RegBus] clint_data_o;              // 写CSR寄存器数据
    // to ex
    wire[`InstAddrBus] clint_int_addr_o;     // 中断入口地址
    wire clint_int_assert_o;   // 中断标志
    //regs模块输出信号
    // to id
    wire [`RegBus] regs_rdata1_o;        // 读寄存器1数据
    wire [`RegBus] regs_rdata2_o;         // 读寄存器2数据
    // to jtag
    wire [`RegBus] jtag_data_o;       // 读寄存器数据
    
    //csr_reg模块输出信号
    wire csr_global_int_en_o;               //全局中断使能标志   
    // to clint
    wire[`RegBus] csr_clint_data_o;       // clint模块读寄存器数据
    wire[`RegBus] csr_clint_csr_mtvec;   // mtvec
    wire[`RegBus] csr_clint_csr_mepc;    // mepc
    wire[`RegBus] csr_clint_csr_mstatus; // mstatus
    // to ex
    wire[`RegBus] csr_ex_data_o;              // ex模块读寄存器数据
    
    //ctrl模块输出信号
    wire[`Hold_Flag_Bus] ctrl_hold_flag_o;
    // to pc_reg
    wire ctrl_jump_flag_o;
    wire[`InstAddrBus] ctrl_jump_addr_o;
    
    //div模块输出信号
    wire [`RegBus] div_result_o;            // 除法结果，高32位是余数，低32位是商
    wire div_ready_o;                       // 运算结束信号
    wire div_busy_o;                        // 正在运算信号
    wire [`RegAddrBus] div_reg_waddr_o;     // 运算结束后需要写的寄存器
    
    assign rib_ex_addr_o = (ex_mem_we_o == `WriteEnable)? ex_mem_waddr_o: ex_mem_raddr_o;
    assign rib_ex_data_o = ex_mem_wdata_o;
    assign rib_ex_req_o = ex_mem_req_o;
    assign rib_ex_we_o = ex_mem_we_o;

    assign rib_pc_addr_o = pc_pc_o;
    
    pc_reg u_pc_reg(
        .clk(clk),        
        .rst(rst),       
        .jump_flag_i(ctrl_jump_flag_o),
        .jump_addr_i(ctrl_jump_addr_o),
        .hold_flag_i(ctrl_hold_flag_o),
        .jtag_reset_flag_i(jtag_reset_flag_i),
        .pc_o(pc_pc_o)
    );
    if_id u_if_id(
        .clk(clk),
        .rst(rst),
        .inst_i(rib_pc_data_i),
        .inst_addr_i(pc_pc_o),
        .hold_flag_i(ctrl_hold_flag_o),
        .int_flag_i(int_i ),
        .int_flag_o(if_int_flag_o),
        .inst_o(if_inst_o),
        .inst_addr_o(if_inst_addr_o)
    );
    id u_id(
        .rst(rst),
        .inst_i(if_inst_o),
        .inst_addr_i(if_inst_addr_o),
        .reg1_rdata_i(regs_rdata1_o),
        .reg2_rdata_i(regs_rdata2_o),
        .csr_rdata_i(csr_ex_data_o),
        .ex_jump_flag_i(ex_jump_flag_o),
        .reg1_raddr_o(id_reg1_raddr_o),
        .reg2_raddr_o(id_reg2_raddr_o),
        .csr_raddr_o(id_csr_raddr_o),
        .op1_o(id_op1_o),
        .op2_o(id_op2_o),
        .op1_jump_o(id_op1_jump_o),
        .op2_jump_o(id_op2_jump_o),
        .inst_o(id_inst_o),
        .inst_addr_o(id_inst_addr_o),
        .reg1_rdata_o(id_reg1_rdata_o),
        .reg2_rdata_o(id_reg2_rdata_o),
        .reg_we_o(id_reg_we_o),
        .reg_waddr_o(id_reg_waddr_o),
        .csr_we_o(id_csr_we_o),
        .csr_rdata_o(id_csr_rdata_o),
        .csr_waddr_o(id_csr_waddr_o)
    );
    regs u_regs(
        .clk(clk),
        .rst(rst),
        .we_i(ex_reg_we_o),          // 写寄存器标志
        .waddr_i(ex_reg_waddr_o),       // 写寄存器地址
        .wdata_i(ex_reg_wdata_o),       // 写寄存器数据
        .jtag_we_i(jtag_reg_we_i),     // 写寄存器标志
        .jtag_addr_i(jtag_reg_addr_i),   // 读、写寄存器地址
        .jtag_data_i(jtag_reg_data_i),   // 写寄存器数据
        .raddr1_i(id_reg1_raddr_o),      // 读寄存器1地址
        .rdata1_o(regs_rdata1_o),      // 读寄存器1数据
        .raddr2_i(id_reg2_raddr_o),      // 读寄存器2地址
        .rdata2_o(regs_rdata2_o),      // 读寄存器2数据
        .jtag_data_o(jtag_reg_data_o)    // 读寄存器数据
    );
    id_ex u_id_ex(
        .clk(clk),
        .rst(rst), 
        .inst_i(id_inst_o),            // 指令内容
        .inst_addr_i(id_inst_addr_o),   // 指令地址
        .reg_we_i(id_reg_we_o),                    // 写通用寄存器标志
        .reg_waddr_i(id_reg_waddr_o),    // 写通用寄存器地址
        .reg1_rdata_i(id_reg1_rdata_o),       // 通用寄存器1读数据
        .reg2_rdata_i(id_reg2_rdata_o),       // 通用寄存器2读数据
        .csr_we_i(id_csr_we_o),                    // 写CSR寄存器标志
        .csr_waddr_i(id_csr_waddr_o),    // 写CSR寄存器地址
        .csr_rdata_i(id_csr_rdata_o),        // CSR寄存器读数据
        .op1_i(id_op1_o),
        .op2_i(id_op2_o),
        .op1_jump_i(id_op1_jump_o),
        .op2_jump_i(id_op2_jump_o),
        .hold_flag_i(ctrl_hold_flag_o), // 流水线暂停标志    
        .op1_o(ie_op1_o),
        .op2_o(ie_op2_o),
        .op1_jump_o(ie_op1_jump_o),
        .op2_jump_o(ie_op2_jump_o),
        .inst_o(ie_inst_o),            // 指令内容
        .inst_addr_o(ie_inst_addr_o),   // 指令地址
        .reg_we_o(ie_reg_we_o),                    // 写通用寄存器标志
        .reg_waddr_o(ie_reg_waddr_o),    // 写通用寄存器地址
        .reg1_rdata_o(ie_reg1_rdata_o),       // 通用寄存器1读数据
        .reg2_rdata_o(ie_reg2_rdata_o),       // 通用寄存器2读数据
        .csr_we_o(ie_csr_we_o),                    // 写CSR寄存器标志
        .csr_waddr_o(ie_csr_waddr_o),    // 写CSR寄存器地址
        .csr_rdata_o(ie_csr_rdata_o)         // CSR寄存器读数据 
    );
    clint u_clint(
        .clk(clk),
        .rst(rst),
        .int_flag_i(if_int_flag_o),//中断输入信号
        .inst_i(id_inst_o),             // 指令内容
        .inst_addr_i(id_inst_addr_o),    // 指令地址
        .jump_flag_i(ex_jump_flag_o),//跳转标志
        .jump_addr_i(ex_jump_addr_o),//跳转地址
        .div_started_i(ex_div_start_o),//除法开始标志
        .hold_flag_i(ctrl_hold_flag_o),  // 流水线暂停标志
        .data_i(csr_clint_data_o),              // CSR寄存器输入数据
        .csr_mtvec(csr_clint_csr_mtvec),           // mtvec寄存器
        .csr_mepc(csr_clint_csr_mepc),            // mepc寄存器
        .csr_mstatus(csr_clint_csr_mstatus),         // mstatus寄存器   
        .global_int_en_i(csr_global_int_en_o),              // 全局中断使能标志
        .hold_flag_o(clint_hold_flag_o),                 // 流水线暂停标志
        .we_o(clint_we_o),                         // 写CSR寄存器标志
        .waddr_o(clint_waddr_o),         // 写CSR寄存器地址
        .raddr_o(clint_raddr_o),         // 读CSR寄存器地址
        .data_o(clint_data_o),              // 写CSR寄存器数据
        .int_addr_o(clint_int_addr_o),     // 中断入口地址
        .int_assert_o(clint_int_assert_o)                  // 中断标志
    );
    csr_reg u_csr_reg(
        .clk(clk),
        .rst(rst),
        .ex_we_i(ex_csr_we_o),                      //ex模块写寄存器标志
        .ex_raddr_i(id_csr_raddr_o),      //ex模块读寄存器地址
        .ex_waddr_i(ex_csr_waddr_o),      //ex模块写寄存器地址
        .ex_data_i(ex_csr_wdata_o),          //ex模块写寄存器数据
        .clint_we_i(clint_we_o),                      //clint模块写寄存器标志
        .clint_raddr_i(clint_raddr_o),      //clint模块读寄存器地址
        .clint_waddr_i(clint_waddr_o),      //clint模块写寄存器地址
        .clint_data_i(clint_data_o),          //clint模块写寄存器数据    
        .global_int_en_o(csr_global_int_en_o),                //全局中断使能标志
        .clint_data_o(csr_clint_data_o),       // clint模块读寄存器数据
        .clint_csr_mtvec(csr_clint_csr_mtvec),   // mtvec
        .clint_csr_mepc(csr_clint_csr_mepc),    // mepc
        .clint_csr_mstatus(csr_clint_csr_mstatus), // mstatus
        .ex_data_o(csr_ex_data_o)             // ex模块读寄存器数据
    );
    ctrl u_ctrl(
        .rst(rst),
        .jump_flag_i(ex_jump_flag_o),
        .jump_addr_i(ex_jump_addr_o),
        .hold_flag_ex_i(ex_hold_flag_o),
        .hold_flag_rib_i(rib_hold_flag_i),
        .jtag_halt_flag_i(jtag_halt_flag_i),
        .hold_flag_clint_i(clint_hold_flag_o),
        .hold_flag_o(ctrl_hold_flag_o),
        .jump_flag_o(ctrl_jump_flag_o),
        .jump_addr_o(ctrl_jump_addr_o)
    );
    ex u_ex(
        .rst(rst),
        .inst_i(ie_inst_o),
        .inst_addr_i(ie_inst_addr_o),
        .reg_we_i(ie_reg_we_o),
        .reg_waddr_i(ie_reg_waddr_o),
        .reg1_rdata_i(ie_reg1_rdata_o),
        .reg2_rdata_i(ie_reg2_rdata_o),
        .op1_i(ie_op1_o),
        .op2_i(ie_op2_o),
        .op1_jump_i(ie_op1_jump_o),
        .op2_jump_i(ie_op2_jump_o),
        .mem_rdata_i(rib_ex_data_i),
        .mem_wdata_o(ex_mem_wdata_o),
        .mem_raddr_o(ex_mem_raddr_o),
        .mem_waddr_o(ex_mem_waddr_o),
        .mem_we_o(ex_mem_we_o),
        .mem_req_o(ex_mem_req_o),
        .reg_wdata_o(ex_reg_wdata_o),
        .reg_we_o(ex_reg_we_o),
        .reg_waddr_o(ex_reg_waddr_o),
        .hold_flag_o(ex_hold_flag_o),
        .jump_flag_o(ex_jump_flag_o),
        .jump_addr_o(ex_jump_addr_o),
        .int_assert_i(clint_int_assert_o),
        .int_addr_i(clint_int_addr_o),
        .div_ready_i(div_ready_o),
        .div_result_i(div_result_o),
        .div_busy_i(div_busy_o),
        .div_reg_waddr_i(div_reg_waddr_o),
        .div_start_o(ex_div_start_o),
        .div_dividend_o(ex_div_dividend_o),
        .div_divisor_o(ex_div_divisor_o),
        .div_op_o(ex_div_op_o),
        .div_reg_waddr_o(ex_div_reg_waddr_o),
        .csr_we_i(ie_csr_we_o),
        .csr_waddr_i(ie_csr_waddr_o),
        .csr_rdata_i(ie_csr_rdata_o),
        .csr_wdata_o(ex_csr_wdata_o),
        .csr_we_o(ex_csr_we_o),
        .csr_waddr_o(ex_csr_waddr_o)
    );
    div u_div(
        .clk(clk),
        .rst(rst),
        .dividend_i(ex_div_dividend_o),
        .divisor_i(ex_div_divisor_o),
        .start_i(ex_div_start_o),
        .op_i(ex_div_op_o),
        .reg_waddr_i(ex_div_reg_waddr_o),
        .result_o(div_result_o),
        .ready_o(div_ready_o),
        .busy_o(div_busy_o),
        .reg_waddr_o(div_reg_waddr_o)
    );
endmodule
