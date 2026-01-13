// tích hợp controller và datapath
module core #(
    parameter CTRL_WIDTH = 8,
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8
) (
    // Clock & Reset
    input wire Clock,
    input wire nReset, // Reset tích cực thấp
    input wire Start,  // Tín hiệu bắt đầu từ Giao diện
    
    // Control Register Inputs
    input wire [CTRL_WIDTH-1:0] LIR,
    input wire [CTRL_WIDTH-1:0] SAR0,
    
    input wire [CTRL_WIDTH-1:0] DAR,
    
    // Data & Address Bus I/O
    output wire MemW_n, // Write Enable (tích cực thấp, tristate)
    output wire MemR_n, // Read Enable (tích cực thấp, tristate)
    input wire [DATA_WIDTH-1:0] data_in,
    output wire [ADDR_WIDTH-1:0] addr_R, // Address Read (tristate)
    output wire [ADDR_WIDTH-1:0] addr_W, // Address Write (tristate)
    output wire [DATA_WIDTH-1:0] data_out, // Data Output (tristate)
    
    // Status Output
    output wire Done 
    // Tín hiệu hoàn thành gửi đến Giao diện
);
// Tín hiệu nội bộ (kết nối giữa Controller và Datapath)
wire a_Sel, b_Sel;
wire LD_i, En_i;
wire EN_A, EN_B, EN_T;
wire i_lt_L;  // i < LIR (từ Datapath)
wire MemW, MemR;
// Tín hiệu điều khiển Memory (tích cực cao, từ Controller)
wire [ADDR_WIDTH-1:0] addr_A, addr_B;
// Address outputs (từ Datapath)
wire [DATA_WIDTH-1:0] D_out; // Data output (từ Datapath)
wire Reset;
// Reset tích cực cao (từ Controller)

// --- 1. Controller Instantiation ---
// Chuyển nReset (active low) thành tín hiệu Reset (active high)
Controller CRTL_U (
    .Clock(Clock),
    .nReset(nReset),
    .Start(Start),
    
    .i_lt_L(i_lt_L),
    
    .a_sel(a_Sel),
    .b_sel(b_Sel),
    .MemR_n(MemR), // MemR trong VHDL của controller là active high
    .MemW_n(MemW), // MemW trong VHDL của controller là active high
    
    .LD_i(LD_i),
    .En_i(En_i),
    .EN_A(EN_A),
   
    .EN_B(EN_B),
    .EN_T(EN_T),
    .reset(Reset), // Reset tích cực cao (Clear Registers)
    .Done(Done)
);
// --- 2. Datapath Instantiation ---
Datapath #(
    .CTRL_WIDTH(CTRL_WIDTH),
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH)
)
Datapath_U (
    .Clock(Clock),
    .Reset(Reset),
    
    .LIR(LIR),
    .SAR0(SAR0),
    .DAR(DAR),
    .a_Sel(a_Sel),
    .b_Sel(b_Sel),
    
    .LD_i(LD_i),
    .En_i(En_i),
    .EN_A(EN_A),
    .EN_B(EN_B),
    .EN_T(EN_T),
    
    .data_in(data_in),
    .addr_a(addr_A),
    .addr_b(addr_B),
    .i_lt_L(i_lt_L),
    
    .data_out(D_out)
);

// --- 3. Logic Tristate Buffer (External Bus) ---
// Các tín hiệu bus bên ngoài được gán 'Z' (trạng thái trở kháng cao) khi Start='0'
// (DMAC không hoạt động)
localparam ADDR_Z = {ADDR_WIDTH{1'bZ}};
localparam DATA_Z = {DATA_WIDTH{1'bZ}};

// MemR_n (Read Enable - Active Low)
assign MemR_n = (Start == 1'b1) ? ~MemR : 1'bZ;
// ~MemR vì MemR là active high trong controller

// MemW_n (Write Enable - Active Low)
assign MemW_n = (Start == 1'b1) ? ~MemW : 1'bZ;
// ~MemW vì MemW là active high trong controller

// Address Read (Addr_R)
assign addr_R = (Start == 1'b1) ? addr_A : ADDR_Z;

// Address Write (Addr_W)
assign addr_W = (Start == 1'b1) ? addr_B : ADDR_Z;

// Data Output (Data_out)
assign data_out = (Start == 1'b1) ? D_out : DATA_Z;

endmodule