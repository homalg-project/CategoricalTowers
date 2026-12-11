#! @Chunk ProsetOfCategory

#! @Example
LoadPackage( "LocalesForCAP", false );
#! true
LoadPackage( "FpCategories", false );
#! true
q := FinQuiver( "q(a,b)[f:a->b,g:b->a]" );
#! FinQuiver( "q(a,b)[f:a→b,g:b→a]" )
F := PathCategory( q );
#! PathCategory( FinQuiver( "q(a,b)[f:a→b,g:b→a]" ) )
C := F / [ [ F.fg, F.id_a ], [ F.gf, F.id_b ] ];
#! PathCategory( FinQuiver( "q(a,b)[f:a→b,g:b→a]" ) )
#! / [ f⋅g = id(a), g⋅f = id(b) ]
P := ProsetOfCategory( C );
#! ProsetOfCategory( PathCategory( FinQuiver( "q(a,b)[f:a→b,g:b→a]" ) )
#! / [ f⋅g = id(a), g⋅f = id(b) ] )
Display( P );
#! A CAP category with name
#! ProsetOfCategory( PathCategory( FinQuiver( "q(a,b)[f:a→b,g:b→a]" ) )
#! / [ f⋅g = id(a), g⋅f = id(b) ] ):
#! 
#! 12 primitive operations were used to derive 86 operations for this category
#! which algorithmically
#! * IsThinCategory
#! * IsCategoryWithDecidableColifts
#! * IsCategoryWithDecidableLifts
#! * IsFiniteCategory
#! * IsFinitelyGeneratedCategory
#! * IsEquippedWithHomomorphismStructure
Display( SetOfObjects( P ) );
#! [ An object in the proset given by: (a), An object in the proset given by: (b) ]
P.a = P.b;
#! false
Display( SetOfMorphisms( P ) );
#! [ A morphism in the proset given by: [id(a)]:(a) → (a),
#!   A morphism in the proset given by: [g]:(b) → (a),
#!   A morphism in the proset given by: [f]:(a) → (b),
#!   A morphism in the proset given by: [id(b)]:(b) → (b) ]
Size( P );
#! 4
Display( SetOfGeneratingMorphisms( P ) );
#! [ A morphism in the proset given by: [f]:(a) → (b),
#!   A morphism in the proset given by: [g]:(b) → (a) ]
Display( List( SetOfMorphisms( P ),
        DecompositionOfMorphismInFinitelyGeneratedCategory ) );
#! [ [  ], [ 1 ], [ 0 ], [  ] ]
# @drop_example_in_Julia
#! @EndExample
