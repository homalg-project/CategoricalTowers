#! @BeginChunk FiniteStrictCoproductCompletionOfObjectFiniteCategory

#! @Example
LoadPackage( "FiniteCocompletions", false );
#! true
q := FinQuiver( "q(a,b,c)[m:a->b,n:b->c]" );
#! FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" )
P := PathCategory( q : skeletal := true );
#! PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) )
mUP := FiniteStrictCoproductCompletionOfObjectFiniteCategory( P );
#! FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#! PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )
a := mUP.a;
#! <A projective object in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
b := mUP.b;
#! <A projective object in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
c := mUP.c;
#! <A projective object in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
m := mUP.m;
#! <A morphism in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
n := mUP.n;
#! <A morphism in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
PreCompose( m, n );
#! <A morphism in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
x := [ 3, [ 1, 2, 0 ] ] / mUP;
#! <An object in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
y := [ 6, [ 3, 2, 1 ] ] / mUP;
#! <An object in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
ix := InjectionOfCofactorOfCoproduct( [ x, y ], 1 );
#! <A morphism in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
iy := InjectionOfCofactorOfCoproduct( [ x, y ], 2 );
#! <A morphism in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
u := UniversalMorphismFromCoproduct( [ ix, iy ] );
#! <A morphism in FiniteStrictCoproductCompletionOfObjectFiniteCategory(
#!  PathCategory( FinQuiver( "q(a,b,c)[m:a→b,n:b→c]" ) ) )>
IsOne( u );
#! true
IsWellDefined( u );
#! true
# @drop_example_in_Julia (was manually added to julia)
#! @EndExample
#! @EndChunk
