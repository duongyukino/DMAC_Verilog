module Ctrl_reg_file #(
    parameter DATA_WIDTH = 8
) (
    // Clock & Reset
    input wire clk,
    input wire rst_n, // Reset tích cực thấp
    
    // Master Interface (CPU Bus)
    input wire cs_n,    // Chip Select tích cực thấp
    input wire iorin_n, // I/O Read tích cực thấp (Store)
    input wire iowin_n, // I/O Write tích cực thấp (Load)
    input wire [3:0] ain,  // Địa chỉ Thanh ghi
    inout wire [DATA_WIDTH-1:0] dbin, // Data Bus (Inout)
    
    // Internal Registers (VHDL dùng buffer, Verilog dùng reg)
    output wire [DATA_WIDTH-1:0] REG_MODE,
    output wire [DATA_WIDTH-1:0] REG_SRC0,
    output wire [DATA_WIDTH-1:0] REG_SRC1,
    output wire [DATA_WIDTH-1:0] REG_DES,
    output wire [DATA_WIDTH-1:0] REG_ROW,
    output wire [DATA_WIDTH-1:0] REG_COL
);
// Khai báo các thanh ghi nội bộ
reg [DATA_WIDTH-1:0] r_REG_MODE;
reg [DATA_WIDTH-1:0] r_REG_SRC0;
reg [DATA_WIDTH-1:0] r_REG_SRC1;
reg [DATA_WIDTH-1:0] r_REG_DES;
reg [DATA_WIDTH-1:0] r_REG_ROW;
reg [DATA_WIDTH-1:0] r_REG_COL;

reg [DATA_WIDTH-1:0] dbin_output_reg; // Thanh ghi lưu giá trị output cho dbin

// Gán output từ thanh ghi nội bộ
assign REG_MODE = r_REG_MODE;
assign REG_SRC0 = r_REG_SRC0;
assign REG_SRC1 = r_REG_SRC1;
assign REG_DES  = r_REG_DES;
assign REG_ROW  = r_REG_ROW;
assign REG_COL  = r_REG_COL;

// Tín hiệu điều khiển tổ hợp (Giống load_n <= cs_n or iowin_n;)
wire load_n = cs_n |
iowin_n;  // Load_n='0' khi (cs_n='0' AND iowin_n='0')
wire store_n = cs_n | iorin_n;
// Store_n='0' khi (cs_n='0' AND iorin_n='0')

// ** Khối Logíc: Ghi/Đọc Register File **
always @(posedge clk or negedge rst_n) begin
    if (~rst_n) begin // Reset bất đồng bộ, tích cực thấp
        // Khởi tạo tất cả thanh ghi về 0
        r_REG_MODE <= {DATA_WIDTH{1'b0}};
        r_REG_SRC0 <= {DATA_WIDTH{1'b0}};
        r_REG_SRC1 <= {DATA_WIDTH{1'b0}};
        r_REG_DES  <= {DATA_WIDTH{1'b0}};
        r_REG_ROW  <= {DATA_WIDTH{1'b0}};
        r_REG_COL  <= {DATA_WIDTH{1'b0}};
        dbin_output_reg <= {DATA_WIDTH{1'bZ}}; // Output bus thả nổi
    end else begin
        // --- 1. Ghi dữ liệu vào thanh ghi (Load) ---
        if (load_n == 1'b0) begin // Tức là cs_n='0' và iowin_n='0'
            case (ain)
                4'b0000: r_REG_MODE <= dbin;
                4'b0001: r_REG_SRC0 <= dbin;
                4'b0010: r_REG_SRC1 <= dbin;
                4'b0011: r_REG_DES  <= dbin;
                4'b0100: r_REG_ROW  <= dbin;
                4'b0101: r_REG_COL  <= dbin;
                default: begin end
            endcase
        end
        
        // --- 2. Đọc dữ liệu từ thanh ghi (Store) ---
        // Phần đọc (Store) cần gán giá trị vào thanh ghi tạm (dbin_output_reg)
        // để logic tristate (inout) bên dưới hoạt động.
        if (store_n == 1'b0) begin // Tức là cs_n='0' và iorin_n='0'
            case (ain)
                4'b0000: dbin_output_reg <= r_REG_MODE;
                4'b0001: dbin_output_reg <= r_REG_SRC0;
                4'b0010: dbin_output_reg <= r_REG_SRC1;
                4'b0011: dbin_output_reg <= r_REG_DES;
                4'b0100: dbin_output_reg <= r_REG_ROW;
                4'b0101: dbin_output_reg <= r_REG_COL;
                // VHDL có thêm 0110 nhưng không làm gì, bỏ qua
                default: dbin_output_reg <= {DATA_WIDTH{1'bZ}};
            endcase
        end else begin
            // Nếu không có hoạt động đọc, bus vẫn thả nổi
            dbin_output_reg <= {DATA_WIDTH{1'bZ}};
        end
    end
end

// Logic Inout/Tristate Buffer
// Gán dbin từ thanh ghi tạm (dbin_output_reg) chỉ khi đang đọc (store_n='0')
// Trong Verilog, inout được gán bằng logic tristate (Z)
assign dbin = (store_n == 1'b0) ?
dbin_output_reg : {DATA_WIDTH{1'bZ}};

endmodule