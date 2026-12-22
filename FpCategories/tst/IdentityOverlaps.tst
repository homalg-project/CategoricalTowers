gap> LoadPackage( "FpCategories", false );
true
gap> START_TEST( "IdentityOverlaps.tst" );
gap> C := PathCategory( FinQuiver( "q(u,z,v,w)[x:u->z,y:z->v]" ) );;
gap> p := PreCompose( C.x, C.y );;
gap> OverlappingCoefficients( C, C.id_w, p ) = [ ];
true
gap> OverlappingCoefficients( C, p, C.id_w ) = [ ];
true
gap> OverlappingCoefficients( C, C.id_z, p ) = [ [ [ C.x, C.y ], [ C.id_u, C.id_v ] ] ];
true
gap> OverlappingCoefficients( C, p, C.id_z ) = [ [ [ C.id_u, C.id_v ], [ C.x, C.y ] ] ];
true
gap> STOP_TEST( "IdentityOverlaps.tst", 1 );
