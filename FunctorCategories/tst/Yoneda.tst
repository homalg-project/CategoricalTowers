gap> LoadPackage( "FunctorCategories", false );
true

#
gap> START_TEST( "Yoneda" );

gap> q := RightQuiver( "q(v1,v2,v3,v4)[m1_2_1:v1->v2,m1_2_2:v1->v2,m1_2_3:v1->v2,m1_3_1:v1->v3,m1_3_2:v1->v3,m1_4_1:v1->v4,m1_4_2:v1->v4,m1_4_3:v1->v4,m2_3_1:v2->v3,m2_3_2:v2->v3,m2_3_3:v2->v3,m3_4_1:v3->v4,m3_4_2:v3->v4,m3_4_3:v3->v4,m3_4_4:v3->v4,m3_4_5:v3->v4,m3_4_6:v3->v4,m3_4_7:v3->v4,m3_4_8:v3->v4,m3_4_9:v3->v4]" );;
gap> C := FreeCategory( q );;
gap> Size( C );
159
gap> PSh := PreSheaves( C );;
gap> PSh.m3_4_6;
<A monomorphism in PreSheaves( FreeCategory( RightQuiver( "q(v1,v2,v3,v4)[m1_2\
_1:v1->v2,m1_2_2:v1->v2,m1_2_3:v1->v2,m1_3_1:v1->v3,m1_3_2:v1->v3,m1_4_1:v1->v\
4,m1_4_2:v1->v4,m1_4_3:v1->v4,m2_3_1:v2->v3,m2_3_2:v2->v3,m2_3_3:v2->v3,m3_4_1\
:v3->v4,m3_4_2:v3->v4,m3_4_3:v3->v4,m3_4_4:v3->v4,m3_4_5:v3->v4,m3_4_6:v3->v4,\
m3_4_7:v3->v4,m3_4_8:v3->v4,m3_4_9:v3->v4]" ) ), SkeletalFinSets )>
gap> # @drop_example_in_Julia
gap> STOP_TEST( "Yoneda" );

