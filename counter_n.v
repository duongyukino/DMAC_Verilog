module counter_n #(
    parameter N = 2
) (
    input wire clk,
    input wire reset,
    input wire enable,
    input wire Load,
    input wire [N-1:0] Din,
    output wire [N-1:0] count // Output là wire vì nó được gán từ reg pre_count
);
// Dùng reg để lưu trạng thái đếm
reg [N-1:0] pre_count;
// Khối always mô tả logic đồng bộ/tuần tự
always @(posedge clk or posedge reset) begin
    if (reset) begin
        // Reset bất đồng bộ, tích cực cao
        pre_count <= {N{1'b0}};
    end else begin
        // Đồng bộ với cạnh lên của clk
        if (Load) begin
            pre_count <= Din;
// Tải dữ liệu khi Load = 1
        end else if (enable) begin
            // Tăng giá trị khi enable = 1
            pre_count <= pre_count + 1;
        end
    end
end

// Gán output (Mô tả gán tín hiệu 'count <= pre_count;')
assign count = pre_count;

endmodule