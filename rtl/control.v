// ============================================================================
// control.v — 控制单元（单周期 CPU）
// 纯组合逻辑，根据 4-bit 操作码生成全部控制信号
// ============================================================================
module control (
    input  wire [3:0]  opcode,       // instruction[15:12]
    output reg         reg_write,    // register file write enable
    output reg         alu_src,      // ALU B input: 0=rs2_data, 1=sign-ext imm
    output reg         alu_op,       // ALU operation: 0=ADD, 1=SUB
    output reg         branch,       // branch instruction (BNE)
    output reg         out_en,       // output enable (OUT)
    output reg         halt          // halt CPU
);

    // Opcode constants
    localparam OP_ADD  = 4'b0000;
    localparam OP_ADDI = 4'b0001;
    localparam OP_BNE  = 4'b0010;
    localparam OP_OUT  = 4'b0011;
    localparam OP_HALT = 4'b0100;

    always @(*) begin
        // Default values
        reg_write = 1'b0;
        alu_src   = 1'b0;
        alu_op    = 1'b0;
        branch    = 1'b0;
        out_en    = 1'b0;
        halt      = 1'b0;

        case (opcode)
            OP_ADD: begin
                reg_write = 1'b1;
                alu_src   = 1'b0;   // use rs2_data
                alu_op    = 1'b0;   // ADD
            end
            OP_ADDI: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;   // use sign-extended immediate
                alu_op    = 1'b0;   // ADD
            end
            OP_BNE: begin
                alu_op    = 1'b1;   // SUB (to compute zero flag)
                branch    = 1'b1;
            end
            OP_OUT: begin
                out_en    = 1'b1;
            end
            OP_HALT: begin
                halt      = 1'b1;
            end
            default: begin
                // unrecognized opcode — no operation
            end
        endcase
    end

endmodule
