module Controller (
    // Inputs
    input wire Clock,
    input wire nReset, // Reset tích cực thấp
    input wire Start,
    input wire i_lt_L, // Comparator output
    
    // Outputs
    output wire a_sel,
    output wire b_sel,
    output wire MemR_n,
    output wire MemW_n,
    output wire LD_i,
    output wire En_i,
    output wire EN_A,
    output wire EN_B,
    
    output wire EN_T,
    output wire reset,
    output wire Done
);
// Khai báo các trạng thái dưới dạng các hằng số (constants)
// STATE 0 -> 4'b00000
localparam S_IDLE     = 5'b00000;
// STATE 0
localparam S_WAIT_START = 5'b00001; // STATE 1
localparam S_LOAD     = 5'b00010;
// STATE 2 (Load data into counters)
localparam S_CHECK    = 5'b00011;
// STATE 3 (Check i < L)
localparam S_READ_MEM = 5'b00100; // STATE 4 (MemR_n='0')
localparam S_REG_T    = 5'b00101;
// STATE 5 (EN_T='1')
localparam S_WRITE_MEM = 5'b00110; // STATE 6 (MemW_n='0')
localparam S_COUNT_REG = 5'b00111;
// STATE 7 (EN_i='1', EN_A='1', EN_B='1')
localparam S_DONE_ASSERT = 5'b01000; // STATE 8 (Done='1')
localparam S_WAIT_END = 5'b01001;
// STATE 9 (Wait Start='0')
localparam S_RETURN_WAIT = 5'b01010; // STATE 10

// Khai báo thanh ghi trạng thái hiện tại (reg) và trạng thái kế tiếp (wire)
reg [4:0] State;
// ** Khối 1: Chuyển đổi Trạng thái (Tuần tự) **
always @(posedge Clock or negedge nReset) begin
    if (~nReset) begin // Reset bất đồng bộ, tích cực thấp
        State <= S_IDLE;
// "00000"
    end else begin
        case (State)
            S_IDLE:          State <= S_WAIT_START;
// "00001"
            S_WAIT_START:    
                if (Start)     State <= S_LOAD;
// "00010"
                else           State <= S_WAIT_START;
// "00001"
            S_LOAD:          State <= S_CHECK;
// "00011"
            S_CHECK:         
                if (i_lt_L)    State <= S_READ_MEM;
// "00100" (i < L)
                else           State <= S_DONE_ASSERT;
// "01000" (i >= L)
            S_READ_MEM:      State <= S_REG_T;
// "00101"
            S_REG_T:         State <= S_WRITE_MEM;
// "00110"
            S_WRITE_MEM:     State <= S_COUNT_REG;
// "00111"
            S_COUNT_REG:     State <= S_CHECK;
// "00011"
            S_DONE_ASSERT:   State <= S_WAIT_END;
// "01001"
            S_WAIT_END:      
                if (~Start)    State <= S_RETURN_WAIT;
// "01010"
                else           State <= S_WAIT_END;
// "01001"
            S_RETURN_WAIT:   State <= S_WAIT_START;
// "00001"
            default:         State <= S_WAIT_START;
// "00001" (WHEN OTHERs)
        endcase
    end
end

// ** Khối 2: Tín hiệu Ngõ ra (Tổ hợp) **
// Sử dụng assign hoặc always @(*) để mô tả logic tổ hợp (giống 'WITH STATE SELECT' trong VHDL)

// 1. Clear Registers
assign reset = (State == S_IDLE) ?
1'b1 : 1'b0; // reset tích cực cao

// 2. Load data into counters
assign LD_i = (State == S_LOAD) ?
1'b1 : 1'b0;

// 3. Enable Counters
assign En_i = (State == S_COUNT_REG) ? 1'b1 : 1'b0;
// 4. Register Select (a_sel, b_sel)
assign a_sel = (State == S_COUNT_REG) ? 1'b1 : 1'b0;
// '1' when "00111"
assign b_sel = (State == S_COUNT_REG) ? 1'b1 : 1'b0;
// '1' when "00111"

// 5. Memory Control (MemR_n, MemW_n)
assign MemR_n = (State == S_READ_MEM) ? 1'b0 : 1'b1;
// '0' when "00100" (Tích cực thấp)
assign MemW_n = (State == S_WRITE_MEM) ? 1'b0 : 1'b1;
// '0' when "00110" (Tích cực thấp)

// 6. Register Enables (EN_A, EN_B, EN_T)
assign EN_A = (State == S_LOAD || State == S_COUNT_REG) ?
1'b1 : 1'b0; // "00010" | "00111"
assign EN_B = (State == S_LOAD || State == S_COUNT_REG) ? 1'b1 : 1'b0;
// "00010" | "00111"
assign EN_T = (State == S_REG_T) ? 1'b1 : 1'b0;
// "00101"

// 7. Done signal
assign Done = (State == S_DONE_ASSERT || State == S_WAIT_END) ? 1'b1 : 1'b0;
// "01000" | "01001"

endmodule