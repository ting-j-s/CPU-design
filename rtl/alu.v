// ============================================================================
// alu.v — 算术逻辑单元
// alu_op=0: result = A + B
// alu_op=1: result = A - B (via two's complement), zero flag for branch
// ============================================================================
module alu (
    input  wire [15:0]  a,
    input  wire [15:0]  b,
    input  wire         alu_op,       // 0=ADD, 1=SUB
    output wire [15:0]  result,
    output wire         zero          // 1 when result == 0 (for BNE)
);

    wire [15:0] sub_result = a - b;
    wire [15:0] add_result = a + b;

    assign result = alu_op ? sub_result : add_result;
    assign zero   = (result == 16'd0);

endmodule
