gap> LoadPackage( "FpLinearCategories", false );
true
gap> START_TEST( "DataTablesOfLinearCategoryEdgeCases.tst" );
gap> k := HomalgFieldOfRationals( );;

# Alternating the option on the same quotient must not reuse the previous result.
gap> q := FinQuiver( "q(u,v)[a:u->v,b:u->v]" );;
gap> L := k[PathCategory( q )];;
gap> B := L / [ L.a ];;
gap> t := DataTablesOfLinearCategory( B : keep_zero_generating_morphisms := true );;
gap> LabelsOfMorphisms( t[2] ) = [ "a", "b" ];
true
gap> t := DataTablesOfLinearCategory( B : keep_zero_generating_morphisms := false );;
gap> LabelsOfMorphisms( t[2] ) = [ "b" ];
true
gap> t := DataTablesOfLinearCategory( B : keep_zero_generating_morphisms := true );;
gap> LabelsOfMorphisms( t[2] ) = [ "a", "b" ];
true

# Two parallel zero arrows are retained alongside a nonzero arrow.
gap> q := FinQuiver( "q(u,v)[a:u->v,b:u->v,c:u->v]" );;
gap> L := k[PathCategory( q )];;
gap> B := L / [ L.a, L.b ];;
gap> A := AlgebroidFromDataTables( B : keep_zero_generating_morphisms := true );;
gap> List( SetOfGeneratingMorphisms( A ), IsZeroForMorphisms ) = [ true, true, false ];
true
gap> SetOfGeneratingMorphisms( A ) = [ A.a, A.b, A.c ];
true

# Proportional arrows remain nonzero and span a one-dimensional Hom space.
gap> q := FinQuiver( "q(u,v)[a:u->v,b:u->v]" );;
gap> L := k[PathCategory( q )];;
gap> B := L / [ L.a - 2 * L.b ];;
gap> A := AlgebroidFromDataTables( B );;
gap> A.a = 2 * A.b and not IsZeroForMorphisms( A.b );
true
gap> Length( BasisOfExternalHom( A.u, A.v ) );
1

# When all arrows vanish, the objects and their identities survive.
gap> q := FinQuiver( "q(u,v,w)[a:u->v,b:v->w]" );;
gap> L := k[PathCategory( q )];;
gap> B := L / [ L.a, L.b ];;
gap> A := AlgebroidFromDataTables( B );;
gap> IsEmpty( SetOfGeneratingMorphisms( A ) );
true
gap> HomomorphismStructureOnObjectsRanks( A ) = [ [ 1, 0, 0 ], [ 0, 1, 0 ], [ 0, 0, 1 ] ];
true
gap> A := AlgebroidFromDataTables( B : keep_zero_generating_morphisms := true );;
gap> List( SetOfGeneratingMorphisms( A ), IsZeroForMorphisms ) = [ true, true ];
true

# No arrows can be retained when all objects are removed.
gap> q := FinQuiver( "q(u,v)[a:u->v]" );;
gap> L := k[PathCategory( q )];;
gap> B := L / [ L.id_u, L.id_v ];;
gap> A := AlgebroidFromDataTables( B );;
gap> IsEmpty( SetOfObjects( A ) );
true
gap> A := AlgebroidFromDataTables( B : keep_zero_generating_morphisms := true );;
gap> IsEmpty( SetOfObjects( A ) );
true
gap> IsEmpty( SetOfGeneratingMorphisms( A ) );
true

# Removing the middle vertex drops its incident arrows and reindexes a.
gap> q := FinQuiver( "q(u,z,v)[x:u->z,y:z->v,a:u->v]" );;
gap> L := k[PathCategory( q )];;
gap> B := L / [ L.id_z, L.a ];;
gap> t := DataTablesOfLinearCategory( B : keep_zero_generating_morphisms := true );;
gap> LabelsOfObjects( t[2] ) = [ "u", "v" ];
true
gap> LabelsOfMorphisms( t[2] ) = [ "a" ];
true
gap> t[7] = [ [ 0, 1, [ 1 ], [ [ 0 ] ] ] ];
true

# Killing z must not annihilate the unrelated paths d and b*c.
gap> q := FinQuiver( "q(u,z,v,w)[x:u->z,y:z->v,b:u->v,c:v->w,d:u->w]" );;
gap> L := k[PathCategory( q )];;
gap> B := L / [ L.id_z, L.d - PreCompose( L.b, L.c ) ];;
gap> A := AlgebroidFromDataTables( B );;
gap> A.d = PreCompose( A.b, A.c ) and not IsZeroForMorphisms( A.d );
true
gap> Length( BasisOfExternalHom( A.u, A.w ) );
1
gap> STOP_TEST( "DataTablesOfLinearCategoryEdgeCases.tst", 1 );
