// Mã nguồn thanh ghi n-bit
module regn #(
    parameter N = 16
) (
    input wire [N-1:0] D,
    input wire Reset,
    input wire Clock,
    input wire En,
    output reg [N-1:0] Q
);
// Khối always @(posedge Clock or posedge Reset)
// mô tả hành vi đồng bộ, tích cực cạnh lên của Clock và 
// reset bất đồng bộ tích cực cao.
always @(posedge Clock or posedge Reset) begin
    if (Reset) begin
        // Reset tích cực cao
        Q <= {N{1'b0}};
// Khởi tạo Q = 0
    end else if (En) begin
        // Tải dữ liệu D khi enable (En) = 1
        Q <= D;
    end
end

endmodule