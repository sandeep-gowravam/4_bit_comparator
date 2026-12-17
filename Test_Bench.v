module test;
reg a0,a1,a2,a3,b0,b1,b2,b3;
wire l,e,g;
comp cut(a0,a1,a2,a3,b0,b1,b2,b3,l,e,g);
initial begin
    $monitor($time,"| A=%b%b%b%b B=%b%b%b%b | l=%b e=%b g=%b", a3,a2,a1,a0, b3,b2,b1,b0, l, e, g);
    {a3,a2,a1,a0} = 4'b1100; {b3,b2,b1,b0} = 4'b1100; #10;
    // Greater than at LSB (13 > 12)
    {a3,a2,a1,a0} = 4'b1101; {b3,b2,b1,b0} = 4'b1100; #10;
    // Less than at bit 2 (11 < 12)
    {a3,a2,a1,a0} = 4'b1011; {b3,b2,b1,b0} = 4'b1100; #10;
    // Greater than at MSB (8 > 7)
    {a3,a2,a1,a0} = 4'b1000; {b3,b2,b1,b0} = 4'b0111; #10;
    // Less than at MSB (7 < 8)
    {a3,a2,a1,a0} = 4'b0111; {b3,b2,b1,b0} = 4'b1000; #10;
    // Less than at LSB (10 < 11)
    {a3,a2,a1,a0} = 4'b1010; {b3,b2,b1,b0} = 4'b1011; #10;
    $finish;
end
endmodule