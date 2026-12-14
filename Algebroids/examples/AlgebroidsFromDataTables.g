#! @BeginChunk Functors_Between_QPA_Algebroid_and_AlgebroidFromDataTables
#! @Example
LoadPackage( "Algebroids", false );
#! true
q := RightQuiver( "q(0,1,2,3)[a:0->1,b:1->3,c:0->2,d:2->3,e:3->3]" );
#! q(0,1,2,3)[a:0->1,b:1->3,c:0->2,d:2->3,e:3->3]
F := FreeCategory( q );
#! FreeCategory( RightQuiver( "q(0,1,2,3)[a:0->1,b:1->3,c:0->2,d:2->3,e:3->3]" ) )
k := HomalgFieldOfRationals( );
#! Q
kF := k[F];
#! Algebroid( Q, FreeCategory( RightQuiver( "q(0,1,2,3)[a:0->1,b:1->3,c:0->2,d:2->3,
#! e:3->3]" ) ) )
B := kF / [ kF.e^3 ];
#! Algebroid( Q, FreeCategory( RightQuiver( "q(0,1,2,3)[a:0->1,b:1->3,c:0->2,d:2->3,
#! e:3->3]" ) ) ) / relations
A := AlgebroidFromDataTables( B );
#! Q-algebroid( {0,1,2,3}[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3] ) defined by
#! 4 objects and 5 generating morphisms
U := IsomorphismOntoAlgebroidFromDataTables( B, A );
#! Isomorphism functor onto algebroid from data tables
V := IsomorphismFromAlgebroidFromDataTables( A, B );
#! Isomorphism functor from algebroid from data tables
alpha := RandomMorphism( A, 10 );;
ApplyFunctor( PreCompose( V, U ), alpha ) = alpha;
#! true
#! #@if ValueOption( "no_precompiled_code" ) <> true
V := ExtendFunctorToAdditiveClosures( V );
#! Extension of Isomorphism functor from algebroid from data tables to
#! additive closures
add_A := SourceOfFunctor( V );
#! AdditiveClosure( Q-algebroid( {0,1,2,3}[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3] )
#! defined by 4 objects and 5 generating morphisms )
IsBound( add_A!.precompiled_functions_added );
#! true
add_B := RangeOfFunctor( V );
#! AdditiveClosure( Algebroid( Q, FreeCategory( RightQuiver( "q(0,1,2,3)[a:0->1,
#! b:1->3,c:0->2,d:2->3,e:3->3]" ) ) ) / relations )
IsBound( add_B!.precompiled_functions_added );
#! true
o1 :=  RandomObject( add_A, [ [ 5 ], [ 1 ] ] );;
o2 :=  RandomObject( add_A, [ [ 5 ], [ 1 ] ] );;
V_o1 := V( o1 );;
V_o2 := V( o2 );;
s1 := Sum( BasisOfExternalHom( o1, o2 ) );;
s2 := Sum( BasisOfExternalHom( V_o1, V_o2 ) );;
V( s1 ) = s2;
#! true
f := RandomMorphism( o1, o2, 20 );;
g := RandomMorphism( o1, o2, 20 );;
V_f := V( f );;
V_g := V( g );;
m1 := UnderlyingMatrix( HomStructure( f, g ) );;
m2 := UnderlyingMatrix( HomStructure( V_f, V_g ) );;
m1 = m2;
#! true
#! #@fi
B_a := kF / [ kF.e^3, kF.a ];;
AlgebroidFromDataTables( B_a );
#! Q-algebroid( {0,1,2,3}[b:1→3,c:0→2,d:2→3,e:3→3] ) defined by
#! 4 objects and 4 generating morphisms
A_a := AlgebroidFromDataTables( B_a : keep_zero_generating_morphisms := true );
#! Q-algebroid( {0,1,2,3}[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3] ) defined by
#! 4 objects and 5 generating morphisms
Perform( SetOfGeneratingMorphisms( A_a ), Display );
#! <0:(0) → (1)>
#! <1*b:(1) → (3)>
#! <1*c:(0) → (2)>
#! <1*d:(2) → (3)>
#! <1*e:(3) → (3)>
U_a := IsomorphismOntoAlgebroidFromDataTables( B_a, A_a );;
List( SetOfGeneratingMorphisms( B_a ), m -> ApplyFunctor( U_a, m ) ) =
  SetOfGeneratingMorphisms( A_a );
#! true
SetOfDefiningLinearRelations( A_a );
#! [ [ 3, 3, [ 1 ], [ [ 4, 4, 4 ] ] ], [ 0, 1, [ 1 ], [ [ 0 ] ] ] ]
B_0 := kF / [ kF.e^3, IdentityMorphism( kF.("0") ) ];;
AlgebroidFromDataTables( B_0 );
#! Q-algebroid( {1,2,3}[b:1→3,d:2→3,e:3→3] ) defined by
#! 3 objects and 3 generating morphisms
A_0 := AlgebroidFromDataTables( B_0 :
                keep_zero_objects := true,
                keep_zero_generating_morphisms := true );
#! Q-algebroid( {0,1,2,3}[a:0→1,b:1→3,c:0→2,d:2→3,e:3→3] ) defined by
#! 4 objects and 5 generating morphisms
List( SetOfObjects( A_0 ), IsZero );
#! [ true, false, false, false ]
List( SetOfGeneratingMorphisms( A_0 ), IsZero );
#! [ true, false, true, false, false ]
SetOfDefiningLinearRelations( A_0 );
#! [ [ 3, 3, [ 1 ], [ [ 4, 4, 4 ] ] ], [ 0, 0, [ 1 ], [ [  ] ] ] ]
#! @EndExample
#! @EndChunk
