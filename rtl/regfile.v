// ============================================================================
// regfile.v — 寄存器堆（16 × 16-bit，3 读端口）
// r0 硬连线为 0，写入 r0 无效
// r2_mon 专用输出端口，始终输出 r2 当前值（用于 LED 显示）
// ============================================================================
module regfile (
    input  wire         clk,
    input  wire         reg_write,    // write enable
    input  wire [3:0]   rs1_addr,     // read port 1 address
    input  wire [3:0]   rs2_addr,     // read port 2 address
    input  wire [3:0]   rd_addr,      // write address
    input  wire [15:0]  rd_data,      // writeback data
    output wire [15:0]  rs1_data,     // read port 1
    output wire [15:0]  rs2_data,     // read port 2
    output wire [15:0]  r2_mon        // monitor port: always = regs[2]
);

    reg [15:0] regs [0:15];

    // Read ports — r0 is hardwired to 0
    assign rs1_data = (rs1_addr == 4'd0) ? 16'd0 : regs[rs1_addr];
    assign rs2_data = (rs2_addr == 4'd0) ? 16'd0 : regs[rs2_addr];

    // Monitor port for LED — r2 always visible
    assign r2_mon = regs[2];

    // Write port — r0 is read-only
    always @(posedge clk) begin
        if (reg_write && (rd_addr != 4'd0))
            regs[rd_addr] <= rd_data;
    end

endmodule
