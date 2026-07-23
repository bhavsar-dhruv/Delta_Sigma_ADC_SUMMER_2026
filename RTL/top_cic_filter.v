module top_cic_filter #(parameter R = 512) (input  clk, input  rst, input  bit_in,  output signed [19:0] data_out, output out_valid);

    // FIX: Properly cast the 1-bit stream to a signed 28-bit value (+1 or -1)
    wire signed [28:0] stage1_in = bit_in ? 29'sd1 : -29'sd1;
    
    wire signed [28:0] int1_out, int2_out, int3_out;

    integrator u_int1 (.clk(clk), .rst(rst), .in(stage1_in), .out(int1_out));
    integrator u_int2 (.clk(clk), .rst(rst), .in(int1_out),  .out(int2_out));
    integrator u_int3 (.clk(clk), .rst(rst), .in(int2_out),  .out(int3_out));

    wire valid;
    decimator #(.R(R)) u_dec (.clk(clk), .rst(rst), .valid(valid));

    wire signed [28:0] comb1_out, comb2_out, comb3_out;

    comb u_comb1 (.clk(clk), .rst(rst), .valid(valid), .in(int3_out),  .out(comb1_out));
    comb u_comb2 (.clk(clk), .rst(rst), .valid(valid), .in(comb1_out), .out(comb2_out));
    comb u_comb3 (.clk(clk), .rst(rst), .valid(valid), .in(comb2_out), .out(comb3_out));

    output_stage u_out (.in(comb3_out), .out(data_out));

    assign out_valid = valid;

endmodule