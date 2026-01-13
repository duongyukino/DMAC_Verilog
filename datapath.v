module Datapath #(
    parameter CTRL_WIDTH = 8,
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8
) (
    // Clock & Reset
    input wire Clock,
    input wire Reset, // Reset tích cực cao
    
    // Control Register Inputs
    input wire [CTRL_WIDTH-1:0] LIR,
    input wire [CTRL_WIDTH-1:0] SAR0,
    input wire [CTRL_WIDTH-1:0] DAR,
    
    // Control Signals from Controller
    input wire
    a_Sel,  // Chọn input cho RegA: SAR0 (0) hoặc A+1 (1)
    input wire b_Sel,  // Chọn input cho RegB: DAR (0) hoặc B+1 (1)
    input wire LD_i,   // Load Counter i
    input wire En_i,   // Enable Counter i
    input wire EN_A,   // Enable Register A
    input wire EN_B,   // Enable Register B
    input wire EN_T,   // Enable Register T
    
    // Data I/O
  
    input wire [DATA_WIDTH-1:0] data_in,
    output wire [DATA_WIDTH-1:0] data_out,
    
    // Address Outputs
    output wire [ADDR_WIDTH-1:0] addr_a,
    output wire [ADDR_WIDTH-1:0] addr_b,
    
    // Comparator Output
    output wire i_lt_L // i < LIR (i_lt_L = 1)
);
// Tín hiệu nội bộ
wire [ADDR_WIDTH-1:0] i; // Ngõ ra bộ đếm i
wire [DATA_WIDTH-1:0] A, B;
// Ngõ ra thanh ghi A, B
wire [DATA_WIDTH-1:0] A_in, B_in;
// Ngõ vào thanh ghi A, B

// Gán tín hiệu ngõ ra địa chỉ
assign addr_a = A;
assign addr_b = B;

// --- Logic tổ hợp (Input Mux cho A và B) ---
// VHDL: B_in <= DAR when b_sel = '0' else (B+1);
assign B_in = (b_Sel == 1'b0) ? DAR : (B + 1);
// VHDL: A_in <= SAR0 when a_sel = '0' else (A+1);
assign A_in = (a_Sel == 1'b0) ?
SAR0 : (A + 1);

// --- Component Instantiation ---

// Thanh ghi A (Register A)
regn #( .N(DATA_WIDTH) )
RegA (
    .D(A_in),
    .Reset(Reset),
    .Clock(Clock),
    .En(EN_A),
    .Q(A)
);
// Thanh ghi B (Register B)
regn #( .N(DATA_WIDTH) )
RegB (
    .D(B_in),
    .Reset(Reset),
    .Clock(Clock),
    .En(EN_B),
    .Q(B)
);
// Thanh ghi T (Register T)
// Ngõ ra của RegT chính là data_out (output)
regn #( .N(DATA_WIDTH) )
RegT (
    .D(data_in),
    .Reset(Reset),
    .Clock(Clock),
    .En(EN_T),
    .Q(data_out) // Gán trực tiếp ra data_out
);
// Bộ đếm i (Counter i)
// Din được gán là (Others => '0') tức là 0
counter_n #( .N(CTRL_WIDTH) )
Cnt_i (
    .clk(Clock),
    .reset(Reset),
    .enable(En_i),
    .Load(LD_i),
    .Din({CTRL_WIDTH{1'b0}}), // Din là 0
    .count(i)
);
// --- Logic So sánh (Comparator) ---
assign i_lt_L = (i < LIR) ? 1'b1 : 1'b0;

endmodule