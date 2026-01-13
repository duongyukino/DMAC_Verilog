module dpmem #(
    parameter DATA_WIDTH = 8,  // Word Width
    parameter ADDR_WIDTH = 8   // Address Width
) (
    input wire Clk,
    input wire nReset, // Reset tích cực thấp
    
    // Writing Port
    input wire [ADDR_WIDTH-1:0] addr_W, 
    input wire Wen,              // Write Enable: Wen='0' là GHI (active low)
    input wire [DATA_WIDTH-1:0] Datain, 
    
    // Reading Port
    input wire [ADDR_WIDTH-1:0] addr_R,
    input wire Ren,              // Read Enable: Ren='0' là ĐỌC (active low)
    output reg [DATA_WIDTH-1:0] Dataout // Output data
);
// Khai báo kiểu mảng (array) cho bộ nhớ
localparam MEM_DEPTH = 1 << ADDR_WIDTH; // 2^ADDR_WIDTH
reg [DATA_WIDTH-1:0] M [0:MEM_DEPTH-1];
// Mảng thanh ghi (bộ nhớ)

// KHAI BÁO BIẾN LẶP NGOÀI KHỐI INITIAL (Đã sửa lỗi biên dịch)
integer i;

// --- Khối INITIAL (Khởi tạo bộ nhớ) ---
// Khối này chỉ chạy một lần khi mô phỏng BẮT ĐẦU.
initial begin
    // Xóa khai báo 'integer i;' ở đây
    for (i = 0; i < MEM_DEPTH; i = i + 1) begin
        M[i] = {DATA_WIDTH{1'b0}};
// Sử dụng blocking assignment (=)
    end
end

// Ghi/Đọc đồng bộ
always @(posedge Clk or negedge nReset) begin
    if (~nReset) begin // Reset bất đồng bộ, tích cực thấp
        Dataout <= {DATA_WIDTH{1'b0}};
    end else begin // Đồng bộ với cạnh lên của Clk
        
        // --- Logic GHI (Write) ---
        if (Wen == 1'b0) begin // Ghi khi Wen='0'
            M[addr_W] <= Datain;
        end
        
        // --- Logic ĐỌC (Read) ---
        if (Ren == 1'b0) begin // Đọc khi Ren='0'
            // Đọc dữ liệu từ bộ nhớ tại addr_R và gán ra Dataout (Đọc đồng bộ)
            Dataout <= M[addr_R];
        end 
    end
end

endmodule