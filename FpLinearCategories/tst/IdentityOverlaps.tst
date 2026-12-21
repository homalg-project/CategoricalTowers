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

# An identity relation reduces paths through its vertex, at either end or inside.
gap> C := PathCategory( FinQuiver( "q(u,z,v,w)[x:u->z,y:z->v,b:u->v,c:v->w,d:u->w]" ) );;
gap> L := k[C];;
gap> IsZeroForMorphisms( ReductionOfMorphism( L, L.x, [ L.id_z ] ) );
true
gap> IsZeroForMorphisms( ReductionOfMorphism( L, L.y, [ L.id_z ] ) );
true
gap> IsZeroForMorphisms( ReductionOfMorphism( L, PreCompose( L.x, L.y ), [ L.id_z ] ) );
true
gap> IsEqualForMorphisms( ReductionOfMorphism( L, L.b, [ L.id_z ] ), L.b );
true
gap> B := L / [ L.id_z, L.d - PreCompose( L.b, L.c ) ];;
gap> IsZeroForMorphisms( B.x ) and IsZeroForMorphisms( B.y );
true
gap> A := AlgebroidFromDataTables( B );;
gap> A.d = PreCompose( A.b, A.c ) and not IsZeroForMorphisms( A.d );
true
gap> Length( BasisOfExternalHom( A.u, A.w ) );
1
gap> STOP_TEST( "IdentityOverlaps.tst", 1 );
