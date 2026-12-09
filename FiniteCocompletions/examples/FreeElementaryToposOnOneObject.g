#! @BeginChunk FreeElementaryToposOnOneObject

#! @Example
LoadPackage( "FunctorCategories", false );
#! true
SkeletalFinBool := Opposite( SkeletalFinSets );
#! Opposite( SkeletalFinSets )
FreeTopos1 := FiniteColimitCompletionWithStrictCoproducts( SkeletalFinBool );
#! FiniteColimitCompletionWithStrictCoproducts( Opposite( SkeletalFinSets ) )
Display( FreeTopos1 );
#! A CAP category with name
#! FiniteColimitCompletionWithStrictCoproducts( Opposite( SkeletalFinSets ) ):
#! 
#! 23 primitive operations were used to derive 118 operations for this category
#! which algorithmically
#! * IsBicartesianCategory
#! and not yet algorithmically
#! * IsFiniteCocompleteCategory
MissingOperationsForConstructivenessOfCategory( FreeTopos1, "IsFiniteCocompleteCategory" );
#! [ "CoequalizerOfIdentityAndAutomorphisms",
#!   "ProjectionOntoCoequalizerOfIdentityAndAutomorphisms",
#!   "UniversalMorphismFromCoequalizerOfIdentityAndAutomorphisms",
#!   "UniversalMorphismFromCoequalizer" ]
Poly := FiniteStrictCoproductCompletionOfUnderlyingCategory( FreeTopos1 );
#! FiniteStrictCoproductCompletion( Opposite( SkeletalFinSets ) )
Display( Poly );
#! A CAP category with name
#! FiniteStrictCoproductCompletion( Opposite( SkeletalFinSets ) ):
#! 
#! 34 primitive operations were used to derive 174 operations for this category
#! which algorithmically
#! * IsCategoryWithDecidableColifts
#! * IsCategoryWithDecidableLifts
#! * IsEquippedWithHomomorphismStructure
#! * IsFiniteCompleteCategory
#! * IsDistributiveCategory
#! and furthermore mathematically
#! * IsStrictCartesianCategory
#! * IsStrictCocartesianCategory
# @drop_example_in_Julia (requires FunctorCategories)
#! @EndExample
#! @EndChunk
