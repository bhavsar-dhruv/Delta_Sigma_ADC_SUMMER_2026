
module output_stage(input signed [28:0] in, output signed [19:0] out);
    wire signed [28:0] rounded = in + 29'sd128;
    assign out = rounded >>> 8; 
endmodule 


