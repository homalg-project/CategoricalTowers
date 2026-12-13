#! @Chunk RelativeDiagonalEmbedding

#! The relative diagonal embedding:

#! @Example
LoadPackage( "FunctorCategories", false );
#! true
q := FinQuiver( "q(S,T)[f:S->T]" );
#! FinQuiver( "q(S,T)[f:S→T]" )
C := PathCategory( q );
#! PathCategory( FinQuiver( "q(S,T)[f:S→T]" ) )
coPSh := FiniteCompletion( C );
#! FiniteCompletion( PathCategory( FinQuiver( "q(S,T)[f:S→T]" ) ) )
S := coPSh.S;
#! <An injective object in FiniteCompletion(\
#!  PathCategory( FinQuiver( "q(S,T)[f:S→T]" ) ) )>
T := coPSh.T;
#! <An injective object in FiniteCompletion(\
#!  PathCategory( FinQuiver( "q(S,T)[f:S→T]" ) ) )>
f := coPSh.f;
#! <An epimorphism in FiniteCompletion(\
#!  PathCategory( FinQuiver( "q(S,T)[f:S→T]" ) ) )>
pi1 := ProjectionInFactorOfFiberProduct( [ f, f ], 1 );
#! <A morphism in FiniteCompletion(\
#!  PathCategory( FinQuiver( "q(S,T)[f:S→T]" ) ) )>
IsEpimorphism( pi1 );
#! true
pi2 := ProjectionInFactorOfFiberProduct( [ f, f ], 2 );
#! <A morphism in FiniteCompletion(\
#!  PathCategory( FinQuiver( "q(S,T)[f:S→T]" ) ) )>
IsEpimorphism( pi2 );
#! true
id_S := IdentityMorphism( S );
#! <An identity morphism in FiniteCompletion(\
#!  PathCategory( FinQuiver( "q(S,T)[f:S→T]" ) ) )>
delta_f := UniversalMorphismIntoFiberProduct( [ f, f ], [ id_S, id_S ] );
#! <A morphism in FiniteCompletion(\
#!  PathCategory( FinQuiver( "q(S,T)[f:S→T]" ) ) )>
IsMonomorphism( delta_f );
#! true
delta_f;
#! <A monomorphism in FiniteCompletion(\
#!  PathCategory( FinQuiver( "q(S,T)[f:S→T]" ) ) )>
#! @EndExample
