

module interface (
    // Clock & Reset
    input wire clock,
    input wire nreset, // Reset tích cực thấp (active low)
    
    // External Handshake Signals
    input wire dreq,  // DMA Request
    input wire Hlda,  // Hold Acknowledge (từ bộ xử lý)
    output wire Hreq,  // Hold Request (gửi đến bộ xử lý)
    output wire Dack,  // DMA Acknowledge (cho thiết bị ngoại vi)
    
    // Internal Signals
    input wire Done,  // Tín hiệu hoàn thành từ Bộ điều khiển
    output wire Start  // Tín hiệu bắt đầu cho Bộ điều khiển
);

// Khai báo các trạng thái dưới dạng các hằng số (localparam)
localparam [2:0] Rst      = 3'b000;
localparam [2:0] Dreq_S   = 3'b001;
localparam [2:0] Hreq_S   = 3'b010;
localparam [2:0] Hlda_S   = 3'b011;
localparam [2:0] Dack_S   = 3'b100;
localparam [2:0] Done_S   = 3'b101;
localparam [2:0] End_S    = 3'b110;

reg [2:0] State; // Thanh ghi trạng thái hiện tại (Tuần tự)

// ** Khối 1: Chuyển đổi Trạng thái (Tuần tự) **
always @(posedge clock or negedge nreset) begin // ĐỒNG BỘ: Luôn cần posedge clock!
    if (~nreset) begin 
        State <= Rst;
    end else begin
        case (State)
            Rst:          State <= Dreq_S;
            
            Dreq_S:
                if (dreq)     State <= Hreq_S;
                else          State <= Dreq_S;
                
            Hreq_S:       State <= Hlda_S;
            
            Hlda_S:
                if (Hlda)     State <= Dack_S; // Khi Hlda=1, chuyển sang Dack_S (lên Dack)
                else          State <= Hlda_S;
                
            Dack_S:       State <= Done_S;
            
            Done_S:
                if (Done)     State <= End_S;
                else          State <= Done_S;
                
            End_S:        State <= Dreq_S;
            
            default:      State <= Rst;
        endcase
    end
end

// ** Khối 2: Tín hiệu Ngõ ra (Tổ hợp - Sửa lỗi xung đột bằng assign) **
// Tín hiệu này tích cực khi đang trong chu trình chiếm bus (Hreq_S -> Done_S)
assign Hreq  = (State == Hreq_S) || (State == Hlda_S) || (State == Dack_S) || (State == Done_S);

// Dack và Start tích cực khi bus đã được cấp và bắt đầu transfer (Dack_S -> Done_S)
assign Dack  = (State == Dack_S) || (State == Done_S);
assign Start = (State == Dack_S) || (State == Done_S);

endmodule