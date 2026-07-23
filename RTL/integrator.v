module integrator(input clk, input rst, input signed [28:0] in, output reg signed [28:0] out);
    always @(posedge clk) begin
        if (rst)
            out <= 29'sd0;
        else
            out <= out + in;
    end
endmodule

