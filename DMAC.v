// Phần chính
module DMAC #(
    parameter CTRL_WIDTH = 8,
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 8
) (
    // Clock & Reset
    input wire Clock, 
    input wire nReset, // Reset tích cực thấp
    
    // External Handshake Signals
    input wire dreq, 
    input wire Hlda,
    output wire Hreq,
    output wire Dack,
    
    // Master Interface (CPU Bus)
    input wire cs_n,    // Chip Select tích cực thấp
    input wire iorin_n, // I/O Read tích cực thấp
    input wire iowin_n, // I/O Write tích cực thấp
    input wire [3:0] ain,  // Address In
    inout wire [DATA_WIDTH-1:0] dbin, // Data Bus (Inout)
    
    // Memory Interface
    output wire MemW_n,
    output wire MemR_n,
    input wire RDY_READ, // (Không dùng trong code VHDL gốc, có thể bỏ qua)
    input wire RDY_Wrt,  // (Không dùng trong code VHDL gốc, có thể bỏ qua)
    input wire [DATA_WIDTH-1:0] data_in,
    output wire [ADDR_WIDTH-1:0] addr_R,
    output wire [ADDR_WIDTH-1:0] addr_W,
    output wire [DATA_WIDTH-1:0] data_out
);
// Tín hiệu nội bộ (Kết nối Ctrl_reg_file và Core)
wire [CTRL_WIDTH-1:0] RIR, CIR, SAR0, SAR1, DAR;
// Giá trị từ Thanh ghi điều khiển
wire [DATA_WIDTH-1:0] REG_MODE, REG_SRC0, REG_SRC1, REG_DES, REG_ROW, REG_COL;
// Thanh ghi nội bộ
wire Start; // Tín hiệu Start từ Interface
wire Done;
// Tín hiệu Done từ Core

// --- 1. Control Register File Instantiation ---
// Gán giá trị thanh ghi cho các tín hiệu internal (Giống RIR <= REG_ROW;)
assign RIR = REG_ROW;
assign CIR = REG_COL;
assign SAR0 = REG_SRC0;
assign SAR1 = REG_SRC1;
assign DAR = REG_DES;
Ctrl_reg_file #( .DATA_WIDTH(DATA_WIDTH) )
U2 (
    .clk(Clock),
    .rst_n(nReset),
    
    // Master interface
    .cs_n(cs_n),
    .iorin_n(iorin_n),
    .iowin_n(iowin_n),
    .ain(ain),
    .dbin(dbin),
    
    // Internal Registers
    .REG_MODE(REG_MODE),
    .REG_SRC0(REG_SRC0),
    .REG_SRC1(REG_SRC1),
    .REG_DES(REG_DES),
    .REG_ROW(REG_ROW),
    .REG_COL(REG_COL)
);
// --- 2. Interface Instantiation ---
interface U0 (
    .clock(Clock),
    .nreset(nReset),
    
    // External
    .dreq(dreq),
    .Hlda(Hlda),
    .Hreq(Hreq),
    .Dack(Dack),
    
    // Internal
    .Done(Done),
    .Start(Start)
);
// --- 3. Core Component Instantiation ---
core #(
    .CTRL_WIDTH(CTRL_WIDTH),
    .DATA_WIDTH(DATA_WIDTH),
    .ADDR_WIDTH(ADDR_WIDTH)
)
U1 (
    .Clock(Clock),
    .nReset(nReset),
    .Start(Start),
    
    .LIR(RIR),   // RIR (Rows/Length) được dùng làm LIR (Length) trong code
    .SAR0(SAR0),
    .DAR(DAR),
    
    .MemW_n(MemW_n),
    .MemR_n(MemR_n),
    
    .data_in(data_in),
    .addr_R(addr_R),
    .Done(Done),
    .addr_W(addr_W),
    .data_out(data_out)
);
endmodule