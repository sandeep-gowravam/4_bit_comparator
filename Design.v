module comp(input a0,a1,a2,a3,b0,b1,b2,b3,output l,e,g);
wire [3:0]ab;
wire [3:0]bb;
wire [11:0]w;
not a00(ab[0],a0);
not a01(ab[1],a1);
not a02(ab[2],a2);
not a03(ab[3],a3);
not b00(bb[0],b0);
not b01(bb[1],b1);
not b02(bb[2],b2);
not b03(bb[3],b3);
//Equal Comparator
xnor e1(w[0],a0,b0);
xnor e2(w[1],a1,b1);
xnor e3(w[2],a2,b2);
xnor e0(w[3],a3,b3);
and eo(e,w[0],w[1],w[2],w[3]);
//Greater Than Comparator
and g0(w[4],a0,bb[0],w[3],w[2],w[1]);
and g1(w[5],a1,bb[1],w[3],w[2]);
and g2(w[6],a2,bb[2],w[3]);
and g3(w[7],a3,bb[3]);
or go(g,w[4],w[5],w[6],w[7]);
//Less Than Comparator
and l0(w[8],b0,ab[0],w[3],w[2],w[1]);
and l1(w[9],b1,ab[1],w[3],w[2]);
and l2(w[10],b2,ab[2],w[3]);
and l3(w[11],b3,ab[3]);
or lo(l,w[8],w[9],w[10],w[11]);
endmodule