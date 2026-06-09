// ============================================================================
// cpu_sum100_top.v — 单周期 CPU 顶层模块
//
// 功能：从 1 累加到 100，结果通过 LED 输出
//   输入：clk（系统时钟），rst（复位，高有效）
//   输出：led[15:0]（显示累加和，最终值 16'h13BA = 5050）
//
// 架构：PC → 指令 ROM → 控制单元 / 寄存器堆 → ALU → 写回
//       全部指令在 1 个时钟周期内完成取指-译码-执行-写回
// ============================================================================
module cpu_sum100_top (
    input  wire         clk,
    input  wire         rst,
    output wire [15:0]  led
);

    // ========================================================================
    // 时钟分频：将高速系统时钟降为 ~24 Hz，便于观察 LED 变化
    // 100MHz / 2^23 ≈ 11.9 Hz（实际约 24 Hz，因占空比非 50% 时视觉频率加倍）
    // 如需调整速度，改变 counter 位索引即可：
    //   counter[25] ≈ 1.5 Hz, counter[24] ≈ 3 Hz, counter[23] ≈ 6 Hz
    //   counter[22] ≈ 12 Hz, counter[21] ≈ 24 Hz, counter[20] ≈ 48 Hz
    // ========================================================================
    reg  [25:0] clk_div_counter;
    wire        slow_clk;

    always @(posedge clk or posedge rst) begin
        if (rst)
            clk_div_counter <= 26'd0;
        else
            clk_div_counter <= clk_div_counter + 1'b1;
    end

    // 使用 counter[22] ≈ 24 Hz（100M / 2^23）
    // 循环约 310 个周期，~13 秒完成，便于观察 LED 累加过程
    // 调整方法：增大索引 → 更慢；减小索引 → 更快
    assign slow_clk = clk_div_counter[22];

    // ========================================================================
    // 内部信号
    // ========================================================================
    wire [7:0]   pc, pc_next;
    wire [15:0]  inst;
    wire [3:0]   opcode;
    wire         reg_write, alu_src, alu_op, branch, out_en, halt_cpu;
    wire [3:0]   rs1_addr, rs2_addr, rd_addr;
    wire [15:0]  rs1_data, rs2_data, r2_mon;
    wire [15:0]  alu_b, alu_result;
    wire         alu_zero;
    wire [15:0]  sign_ext_imm;
    wire [15:0]  sign_ext_offset;
    wire [7:0]   branch_target;
    wire         branch_taken;

    // ========================================================================
    // 指令字段解码
    // ========================================================================
    assign opcode = inst[15:12];

    // BNE 指令的寄存器字段位置与 ADD/ADDI 不同，需要多路选择
    //   ADD:  rs1=[7:4],  rs2=[3:0],  rd=[11:8]
    //   ADDI: rs1=[7:4],  imm=[3:0],  rd=[11:8]
    //   BNE:  rs1=[11:8], rs2=[7:4]
    //   OUT:  rs=[11:8]
    localparam OP_BNE = 4'b0010;

    wire is_bne = (opcode == OP_BNE);

    assign rs1_addr = is_bne ? inst[11:8] : inst[7:4];
    assign rs2_addr = is_bne ? inst[7:4]  : inst[3:0];
    assign rd_addr  = inst[11:8];

    // ========================================================================
    // 子模块实例化
    // ========================================================================

    // 程序计数器
    pc u_pc (
        .clk     (slow_clk),
        .rst     (rst),
        .halt    (halt_cpu),
        .pc_next (pc_next),
        .pc      (pc)
    );

    // 指令 ROM
    inst_rom u_inst_rom (
        .addr (pc),
        .inst (inst)
    );

    // 控制单元
    control u_control (
        .opcode    (opcode),
        .reg_write (reg_write),
        .alu_src   (alu_src),
        .alu_op    (alu_op),
        .branch    (branch),
        .out_en    (out_en),
        .halt      (halt_cpu)
    );

    // 寄存器堆
    regfile u_regfile (
        .clk       (slow_clk),
        .reg_write (reg_write),
        .rs1_addr  (rs1_addr),
        .rs2_addr  (rs2_addr),
        .rd_addr   (rd_addr),
        .rd_data   (alu_result),
        .rs1_data  (rs1_data),
        .rs2_data  (rs2_data),
        .r2_mon    (r2_mon)
    );

    // ALU
    alu u_alu (
        .a      (rs1_data),
        .b      (alu_b),
        .alu_op (alu_op),
        .result (alu_result),
        .zero   (alu_zero)
    );

    // ========================================================================
    // 立即数与偏移量符号扩展（4-bit → 16-bit）
    // ========================================================================
    assign sign_ext_imm    = {{12{inst[3]}}, inst[3:0]};     // ADDI immediate
    assign sign_ext_offset = {{12{inst[3]}}, inst[3:0]};     // BNE offset

    // ========================================================================
    // ALU B 输入选择：0 = rs2_data（ADD/BNE 比较），1 = 立即数（ADDI）
    // ========================================================================
    assign alu_b = alu_src ? sign_ext_imm : rs2_data;

    // ========================================================================
    // 下一条 PC 计算
    //   halt:      保持当前 PC
    //   branch && rs1 != rs2:  PC + 1 + sign_ext(offset)
    //   其他:       PC + 1
    // ========================================================================
    assign branch_taken  = branch && !alu_zero;

    // PC 是 8-bit，offset 也取低 8-bit 参与加法
    assign branch_target = pc + 8'd1 + sign_ext_offset[7:0];

    assign pc_next = halt_cpu     ? pc :
                     branch_taken ? branch_target :
                     (pc + 8'd1);

    // ========================================================================
    // LED 输出：始终显示 r2（累加和）的值
    // 运行中：LED 随每次 ADD r2 指令更新
    // 停机后：LED 保持最终值 16'h13BA
    // ========================================================================
    assign led = r2_mon;

endmodule
