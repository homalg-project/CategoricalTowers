#! @BeginChunk PreSheavesOfPathCategories

#! A presheaf on a path category, on a quotient of a path category, or on a linear closure thereof
#! is given by its values on the objects and on the generating morphisms.
#! Its value on an arbitrary morphism is computed by writing the morphism
#! as a word resp. as a linear combination of words in the generating morphisms.
#! The presheaf is well-defined if these values respect the defining relations of the category,
#! which are given by words resp. by linear combinations of words in the generating morphisms.

#! @Example
LoadPackage( "FunctorCategories", false );
#! true
C := PathCategory( FinQuiver( "q(u,v)[a:u->v,e:u->u,f:u->u]" ) );
#! PathCategory( FinQuiver( "q(u,v)[a:u→v,e:u→u,f:u→u]" ) )
PSh := PreSheaves( C, SkeletalFinSets );;
u := FinSet( SkeletalFinSets, 3 );
#! |3|
v := FinSet( SkeletalFinSets, 1 );
#! |1|
a := MapOfFinSets( SkeletalFinSets, v, [ 2 ], u );
#! |1| → |3|
e := MapOfFinSets( SkeletalFinSets, u, [ 1, 2, 0 ], u );
#! |3| → |3|
f := MapOfFinSets( SkeletalFinSets, u, [ 1, 0, 2 ], u );
#! |3| → |3|
F := CreatePreSheafByValues( PSh, [ u, v ], [ a, e, f ] );;
IsWellDefined( F );
#! true
Display( F( PreComposeList( [ C.e, C.f, C.a ] ) ) );
#! { 0 } ⱶ[ 0 ]→ { 0, 1, 2 }
Display( F( PreComposeList( [ C.f, C.e, C.a ] ) ) );
#! { 0 } ⱶ[ 1 ]→ { 0, 1, 2 }
Display( F( IdentityMorphism( C.u ) ) );
#! { 0, 1, 2 } ⱶ[ 0 .. 2 ]→ { 0, 1, 2 }
qC := C / [ [ PreCompose( C.e, C.f ), PreCompose( C.f, C.e ) ] ];
#! PathCategory( FinQuiver( "q(u,v)[a:u→v,e:u→u,f:u→u]" ) ) / [ e⋅f = f⋅e ]
PSh := PreSheaves( qC, SkeletalFinSets );;
F := CreatePreSheafByValues( PSh, [ u, v ], [ a, e, f ] );;
IsWellDefined( F );
#! false
G := CreatePreSheafByValues( PSh, [ u, v ], [ a, e, PreCompose( e, e ) ] );;
IsWellDefined( G );
#! true
Display( G( PreComposeList( [ qC.f, qC.e, qC.a ] ) ) );
#! { 0 } ⱶ[ 2 ]→ { 0, 1, 2 }
k := HomalgFieldOfRationals( );
#! Q
kqC := k[qC];
#! Q-LinearClosure( PathCategory( FinQuiver( "q(u,v)[a:u→v,e:u→u,f:u→u]" ) )
#! / [ e⋅f = f⋅e ] )
rows := CategoryOfRows( k );
#! Rows( Q )
PSh := PreSheaves( kqC, rows );;
a := HomalgMatrix( [ [ 1, 0 ] ], 1, 2, k ) / rows;
#! <A morphism in Rows( Q )>
e := HomalgMatrix( [ [ 0, 1 ], [ 1, 1 ] ], 2, 2, k ) / rows;
#! <A morphism in Rows( Q )>
f := HomalgMatrix( [ [ 0, 1 ], [ 0, 0 ] ], 2, 2, k ) / rows;
#! <A morphism in Rows( Q )>
F := CreatePreSheafByValues( PSh, [ 2 / rows, 1 / rows ], [ a, e, f ] );;
IsWellDefined( F );
#! false
G := CreatePreSheafByValues( PSh,
             [ 2 / rows, 1 / rows ], [ a, e, PreCompose( e, e ) ] );;
IsWellDefined( G );
#! true
m := 2 * PreCompose( kqC.e, kqC.a ) - 3 * PreCompose( kqC.f, kqC.a );
#! 2*[e⋅a] + (-3)*[f⋅a]:(u) → (v)
Display( G( m ) );
#! Source: 
#! A row module over Q of rank 1
#! 
#! Matrix: 
#! [ [  -3,  -1 ] ]
#! 
#! Range: 
#! A row module over Q of rank 2
#! 
#! A morphism in Rows( Q )
IsZero( G( ZeroMorphism( kqC.u, kqC.v ) ) );
#! true
A := kqC / [ PreCompose( kqC.e, kqC.e ) - kqC.e - IdentityMorphism( kqC.u ),
             kqC.f - kqC.e - IdentityMorphism( kqC.u ) ];;
PSh := PreSheaves( A, rows );;
G := CreatePreSheafByValues( PSh,
             [ 2 / rows, 1 / rows ], [ a, e, PreCompose( e, e ) ] );;
IsWellDefined( G );
#! true
H := CreatePreSheafByValues( PSh, [ 2 / rows, 1 / rows ], [ a, e, e ] );;
IsWellDefined( H );
#! false
#! @EndExample

#! @EndChunk
