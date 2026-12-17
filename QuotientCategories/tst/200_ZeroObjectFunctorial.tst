# A primitive operation taking only the category must not generate a trailing comma.
gap> LoadPackage( "QuotientCategories", false );;
gap> C := CreateCapCategory( "Test zero" );;
gap> SetIsAdditiveCategory( C, true );;
gap> AddIsCongruentForMorphisms( C, { cat, f, g } -> true );;
gap> AddZeroObject( C, cat -> CreateCapCategoryObjectWithAttributes( cat ) );;
gap> AddZeroObjectFunctorial( C, cat -> CreateCapCategoryMorphismWithAttributes( cat, ZeroObject( cat ), ZeroObject( cat ) ) );;
gap> Finalize( C );;
gap> Q := QuotientCategory( rec( underlying_category := C, congruence_func := { f, g } -> true, nr_arguments_of_congruence_func := 2 ) );;
gap> IsIdenticalObj( UnderlyingCell( ZeroObjectFunctorial( Q ) ), ZeroObjectFunctorial( C ) );
true
gap> # @drop_example_in_Julia
