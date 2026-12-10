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
#! 9 primitive operations were used to derive 87 operations for this category
#! which algorithmically
#! * IsCategoryWithDecidableColifts
#! * IsCategoryWithDecidableLifts
#! * IsPosetCategory
#! * IsFiniteCategory
#! * IsEquippedWithHomomorphismStructure
#! and not yet algorithmically
#! * IsFinitelyGeneratedCategory
SetOfObjects( P );
#! [ An object in the poset given by: (a) ]
P.a = P.b;
#! true
Length( SetOfMorphisms( P ) );
#! 1
Size( P );
#! 1
SetOfGeneratingMorphisms( P );
#! [  ]
# @drop_example_in_Julia (the operation SetOfGeneratingMorphisms requires Digraphs)
#! @EndExample
