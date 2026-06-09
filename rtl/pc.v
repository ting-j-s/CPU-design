// ============================================================================
// pc.v — 程序计数器
// 同步复位，halt 时保持当前值
// ============================================================================
module pc (
    input  wire         clk,
    input  wire         rst,
    input  wire         halt,
    input  wire [7:0]   pc_next,      // next PC value
    output reg  [7:0]   pc            // current PC
);

    always @(posedge clk or posedge rst) begin
        if (rst)
            pc <= 8'd0;
        else if (!halt)
            pc <= pc_next;
        // when halted, pc holds its value
    end

endmodule
