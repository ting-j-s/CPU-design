// ============================================================================
// inst_rom.v — 指令 ROM（只读，固化累加程序）
// 程序：sum = 1 + 2 + ... + 100 = 5050 = 0x13BA
//
// 寄存器分配：
//   r0 = 0 (硬连线)
//   r1 = 循环计数器 i
//   r2 = 累加和 sum
//   r3 = 增量 1
//   r4 = 循环上限 100（通过倍增构造）
// ============================================================================
module inst_rom (
    input  wire [7:0]   addr,         // PC address
    output wire [15:0]  inst          // 16-bit instruction
);

    reg [15:0] rom [0:15];
    assign inst = rom[addr];

    integer i;
    initial begin
        for (i = 0; i < 16; i = i + 1)
            rom[i] = 16'h0000;        // NOP-like default

        // === 初始化 ===
        rom[ 0] = 16'h1100;           // ADDI r1, r0, 0   — counter = 0
        rom[ 1] = 16'h1200;           // ADDI r2, r0, 0   — sum = 0
        rom[ 2] = 16'h1301;           // ADDI r3, r0, 1   — inc = 1

        // === 构造 r4 = 100（倍增法：3 → 6 → 12 → 24 → 48 → 96 → 100）===
        rom[ 3] = 16'h1403;           // ADDI r4, r0, 3   — r4 = 3
        rom[ 4] = 16'h0444;           // ADD  r4, r4, r4  — r4 = 6
        rom[ 5] = 16'h0444;           // ADD  r4, r4, r4  — r4 = 12
        rom[ 6] = 16'h0444;           // ADD  r4, r4, r4  — r4 = 24
        rom[ 7] = 16'h0444;           // ADD  r4, r4, r4  — r4 = 48
        rom[ 8] = 16'h0444;           // ADD  r4, r4, r4  — r4 = 96
        rom[ 9] = 16'h1444;           // ADDI r4, r4, 4   — r4 = 100

        // === 循环：for (i=1; i<=100; i++) sum += i ===
        rom[10] = 16'h0113;           // ADD  r1, r1, r3  — counter++
        rom[11] = 16'h0221;           // ADD  r2, r2, r1  — sum += counter
        rom[12] = 16'h214D;           // BNE  r1, r4, -3  — if counter!=100 goto 10

        // === 输出与停机 ===
        rom[13] = 16'h3200;           // OUT  r2         — output sum = 5050
        rom[14] = 16'h4000;           // HALT            — stop CPU
        // rom[15] already 0 (NOP)
    end

endmodule
