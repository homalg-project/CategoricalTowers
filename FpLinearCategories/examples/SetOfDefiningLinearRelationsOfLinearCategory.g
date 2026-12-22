#! @BeginChunk SetOfDefiningLinearRelationsOfLinearCategory

#! The &CAP; operation <C>SetOfDefiningLinearRelationsOfLinearCategory</C>
#! returns the defining linear relations of a finitely presented linear category.
#! Each relation is a quadruple consisting of the $0$-based positions of
#! its source and its target in <C>SetOfObjects</C>, a list of coefficients, and
#! a list of words in the generating morphisms.
#! It states that the corresponding linear combination of the words is zero.
#! A linear closure of a path category is free, so it has no relations.
#! The relations of a linear closure of a quotient of a path category
#! are the linearized relations of the quotient:

#! @Example
LoadPackage( "FpLinearCategories", false );
#! true
C := PathCategory( FinQuiver( "q(X,Y)[a:X->Y,b:X->Y,e:Y->Y]" ) );
#! PathCategory( FinQuiver( "q(X,Y)[a:X→Y,b:X→Y,e:Y→Y]" ) )
quo_C := C / [ [ PreCompose( C.e, C.e ), C.e ] ];
#! PathCategory( FinQuiver( "q(X,Y)[a:X→Y,b:X→Y,e:Y→Y]" ) ) / [ e^2 = e ]
ViewObj( SetOfDefiningRelationsOfCategory( quo_C ) );
#! [ [ 1, 1, [ 2, 2 ], [ 2 ] ] ]
k := HomalgFieldOfRationals( );;
kC := k[C];
#! Q-LinearClosure( PathCategory( FinQuiver(
#! "q(X,Y)[a:X→Y,b:X→Y,e:Y→Y]" ) ) )
ViewObj( SetOfDefiningLinearRelationsOfLinearCategory( kC ) );
#! [  ]
k_quo_C := k[quo_C];
#! Q-LinearClosure( PathCategory( FinQuiver(
#! "q(X,Y)[a:X→Y,b:X→Y,e:Y→Y]" ) ) / [ e^2 = e ] )
ViewObj( SetOfDefiningLinearRelationsOfLinearCategory( k_quo_C ) );
#! [ [ 1, 1, [ 1, -1 ], [ [ 2, 2 ], [ 2 ] ] ] ]
#! @EndExample

#! The relations of a quotient category of a linear closure are the relations
#! of the linear closure together with the decompositions of the relations
#! defining the quotient category:

#! @Example
quo_kC := kC / [ PreCompose( kC.e, kC.e ) - kC.e,
                 PreCompose( kC.a, kC.e ) - 3 * PreCompose( kC.b, kC.e ) ];
#! Q-LinearClosure( PathCategory( FinQuiver(
#! "q(X,Y)[a:X→Y,b:X→Y,e:Y→Y]" ) ) ) / [ 1*e^2 + (-1)*e, 1*a⋅e + (-3)*b⋅e ]
relations := SetOfDefiningLinearRelationsOfLinearCategory( quo_kC );;
ViewObj( relations );
#! [ [ 1, 1, [ 1, -1 ], [ [ 2, 2 ], [ 2 ] ] ],
#!   [ 0, 1, [ 1, -3 ], [ [ 0, 2 ], [ 1, 2 ] ] ] ]
quo_k_quo_C := k_quo_C / [ PreCompose( k_quo_C.a, k_quo_C.e ) - 3 * PreCompose( k_quo_C.b, k_quo_C.e ) ];
#! Q-LinearClosure( PathCategory( FinQuiver(
#! "q(X,Y)[a:X→Y,b:X→Y,e:Y→Y]" ) ) / [ e^2 = e ] ) / [ 1*[a⋅e] + (-3)*[b⋅e] ]
SetOfDefiningLinearRelationsOfLinearCategory( quo_k_quo_C ) = relations;
#! true
#! @EndExample

#! Evaluating a relation on the generating morphisms of the free linear category
#! recovers the corresponding element of the ideal,
#! which becomes zero in the two quotient categories:

#! @Example
value := { cat, relation } ->
           LinearCombinationOfMorphisms( cat,
                   SetOfObjects( cat )[1 + relation[1]],
                   relation[3],
                   List( relation[4], w -> PreComposeList( cat,
                           SetOfObjects( cat )[1 + relation[1]],
                           SetOfGeneratingMorphisms( cat ){1 + w},
                           SetOfObjects( cat )[1 + relation[2]] ) ),
                   SetOfObjects( cat )[1 + relation[2]] );;
ViewObj( List( relations, relation -> value( kC, relation ) ) );
#! [ 1*e^2 + (-1)*e:(Y) → (Y), 1*a⋅e + (-3)*b⋅e:(X) → (Y) ]
ForAll( relations, relation ->
        IsZeroForMorphisms( value( quo_kC, relation ) ) );
#! true
ForAll( relations, relation ->
        IsZeroForMorphisms( value( quo_k_quo_C, relation ) ) );
#! true
#! @EndExample

#! @EndChunk
