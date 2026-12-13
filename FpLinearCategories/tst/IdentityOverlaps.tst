gap> LoadPackage( "FpLinearCategories", false );
true
gap> START_TEST( "IdentityOverlaps.tst" );

# Killing an isolated vertex must not annihilate unrelated parallel arrows.
gap> k := HomalgFieldOfRationals( );;
gap> C := PathCategory( FinQuiver( "q(u,z,v)[a:u->v,b:u->v]" ) );;
gap> L := k[C];;
gap> B := L / [ L.id_z, L.a - L.b ];;
gap> B.a = B.b and not IsZeroForMorphisms( B.a );
true
gap> Length( BasisOfExternalHom( B.u, B.v ) ) = 1;
true
gap> STOP_TEST( "IdentityOverlaps.tst", 1 );
