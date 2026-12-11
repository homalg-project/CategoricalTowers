#! @Chunk PosetOfCategory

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
P := PosetOfCategory( C );
#! PosetOfCategory( PathCategory( FinQuiver( "q(a,b)[f:a→b,g:b→a]" ) )
#! / [ f⋅g = id(a), g⋅f = id(b) ] )
Display( P );
#! A CAP category with name
#! PosetOfCategory( PathCategory( FinQuiver( "q(a,b)[f:a→b,g:b→a]" ) )
#! / [ f⋅g = id(a), g⋅f = id(b) ] ):
#! 
#! 9 primitive operations were used to derive 88 operations for this category
#! which algorithmically
#! * IsCategoryWithDecidableColifts
#! * IsCategoryWithDecidableLifts
#! * IsPosetCategory
#! * IsFiniteCategory
#! * IsFinitelyGeneratedCategory
#! * IsEquippedWithHomomorphismStructure
SetOfObjects( P );
#! [ An object in the poset given by: (a) ]
P.a = P.b;
#! true
Size( P );
#! 1
Display( SetOfMorphisms( P ) );
#! [ A morphism in the poset given by: [id(a)]:(a) → (a) ]
Display( SetOfGeneratingMorphisms( P ) );
#! [  ]
Display( List( SetOfMorphisms( P ),
        DecompositionOfMorphismInFinitelyGeneratedCategory ) );
#! [ [  ] ]
# @drop_example_in_Julia (the operation SetOfGeneratingMorphisms requires Digraphs)
#! @EndExample
