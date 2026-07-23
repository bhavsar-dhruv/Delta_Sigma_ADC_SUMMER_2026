module decimator #(
    parameter R = 512
) (
    input clk,
    input rst,
    output reg valid
);
    integer count;
    always @(posedge clk or posedge rst)
        if (rst) begin
            count <= 0;
            valid <= 0;
        end
        else if (count == R-1) begin
            count <= 0;
            valid <= 1;
        end
        else begin
            count <= count + 1;
            valid <= 0;
        end
endmodule