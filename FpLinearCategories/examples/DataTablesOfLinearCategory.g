#! @BeginChunk DataTablesOfLinearCategory

#! By default the generating morphisms which are zero do not occur in the data tables.
#! In the following example the generating morphism $a$ is zero:

#! @Example
LoadPackage( "FpLinearCategories", false );
#! true
k := HomalgFieldOfRationals( );;
q := FinQuiver( "q(u,v,w)[a:u->v,b:u->v,c:v->w,d:w->w]" );;
kC := k[PathCategory( q )];;
B := kC / [ kC.a, kC.d^2 ];;
ViewObj( List( SetOfGeneratingMorphisms( B ), IsZeroForMorphisms ) );
#! [ true, false, false, false ]
data_tables := DataTablesOfLinearCategory( B );;
data_tables[2];
#! FinQuiver( "q(u,v,w)[b:u→v,c:v→w,d:w→w]" )
ViewObj( data_tables[7] );
#! [ [ 2, 2, [ 1 ], [ [ 2, 2 ] ] ] ]
#! @EndExample

#! With the option <C>keep_zero_generating_morphisms</C> the generating morphism $a$ is kept.
#! Then the quiver in the data tables is the quiver of $B$ and
#! the defining linear relations of $B$ need not be rewritten.
#! The matrices of $\mathrm{Hom}(o,a)$ and $\mathrm{Hom}(a,o)$ are zero matrices:

#! @Example
data_tables :=
  DataTablesOfLinearCategory( B : keep_zero_generating_morphisms := true );;
data_tables[2];
#! FinQuiver( "q(u,v,w)[a:u→v,b:u→v,c:v→w,d:w→w]" )
data_tables[7] = SetOfDefiningLinearRelationsOfLinearCategory( B );
#! true
ViewObj( data_tables[7] );
#! [ [ 0, 1, [ 1 ], [ [ 0 ] ] ], [ 2, 2, [ 1 ], [ [ 3, 3 ] ] ] ]
Display( data_tables[4][1] );
#! [ [ [ 0 ] ], [ [ 1 ] ], [ [ 1, 0 ] ], [ [ 0, 1 ], [ 0, 0 ] ] ]
DataTablesOfLinearCategory( B )[2];
#! FinQuiver( "q(u,v,w)[b:u→v,c:v→w,d:w→w]" )
#! @EndExample

#! The option is also accepted by <C>AlgebroidFromDataTables</C>:

#! @Example
A := AlgebroidFromDataTables( B : keep_zero_generating_morphisms := true );
#! Q-algebroid( {u,v,w}[a:u→v,b:u→v,c:v→w,d:w→w] ) defined by
#! 3 objects and 4 generating morphisms
Perform( SetOfGeneratingMorphisms( A ), Display );
#! <0:(u) → (v)>
#! <1*b:(u) → (v)>
#! <1*c:(v) → (w)>
#! <1*d:(w) → (w)>
PreCompose( A.a, A.c );
#! <0:(u) → (w)>
PreCompose( A.b, A.c );
#! <1*b⋅c:(u) → (w)>
HomomorphismStructureOnObjectsRanks( A ) = HomomorphismStructureOnObjectsRanks( AlgebroidFromDataTables( B ) );
#! true
SetOfDefiningLinearRelations( A ) = SetOfDefiningLinearRelationsOfLinearCategory( B );
#! true
A_fail := AlgebroidFromDataTables(
                  Concatenation( data_tables{[ 1 .. 6 ]}, [ fail ] ) );;
Perform( SetOfDefiningLinearRelations( A_fail ), Display );
#! [ 0, 1, [ 1 ], [ [ 0 ] ] ]
#! [ 0, 2, [ 1 ], [ [ 1, 2, 3, 3 ] ] ]
#! [ 1, 2, [ 1 ], [ [ 2, 3, 3 ] ] ]
#! [ 2, 2, [ 1 ], [ [ 3, 3 ] ] ]
#! @EndExample

#! By default the objects which are zero do not occur in the data tables either,
#! hence neither do the generating morphisms starting or ending at such an object.
#! In the following example the object $w$ is zero,
#! so $c$ and $d$ are removed even if the option <C>keep_zero_generating_morphisms</C> is set:

#! @Example
B := kC / [ kC.a, kC.id_w ];;
ViewObj( List( SetOfObjects( B ), IsZeroForObjects ) );
#! [ false, false, true ]
ViewObj( List( SetOfGeneratingMorphisms( B ), IsZeroForMorphisms ) );
#! [ true, false, true, true ]
DataTablesOfLinearCategory( B )[2];
#! FinQuiver( "q(u,v)[b:u→v]" )
data_tables :=
  DataTablesOfLinearCategory( B : keep_zero_generating_morphisms := true );;
data_tables[2];
#! FinQuiver( "q(u,v)[a:u→v,b:u→v]" )
ViewObj( data_tables[7] );
#! [ [ 0, 1, [ 1 ], [ [ 0 ] ] ] ]
#! @EndExample

#! With the option <C>keep_zero_objects</C> the object $w$ is kept.
#! The bases of all external homs from and into $w$ are empty and
#! the defining linear relations contain the relation $\mathrm{id}_w = 0$,
#! which is encoded by the empty word:

#! @Example
data_tables := DataTablesOfLinearCategory( B : keep_zero_objects := true );;
data_tables[2];
#! FinQuiver( "q(u,v,w)[b:u→v]" )
Display( data_tables[3] );
#! [ [ [ [  ] ], [ [ 1 ] ], [  ] ], [ [  ], [ [  ] ], [  ] ], [ [  ], [  ], [  ] ] ]
ViewObj( data_tables[7] );
#! [ [ 2, 2, [ 1 ], [ [  ] ] ] ]
#! @EndExample

#! If both options are set, then the quiver in the data tables is the quiver of $B$ and
#! the defining linear relations of $B$ need not be rewritten:

#! @Example
data_tables := DataTablesOfLinearCategory( B :
                       keep_zero_objects := true,
                       keep_zero_generating_morphisms := true );;
data_tables[2];
#! FinQuiver( "q(u,v,w)[a:u→v,b:u→v,c:v→w,d:w→w]" )
data_tables[7] = SetOfDefiningLinearRelationsOfLinearCategory( B );
#! true
ViewObj( data_tables[7] );
#! [ [ 0, 1, [ 1 ], [ [ 0 ] ] ], [ 2, 2, [ 1 ], [ [  ] ] ] ]
A := AlgebroidFromDataTables( B :
              keep_zero_objects := true,
              keep_zero_generating_morphisms := true );
#! Q-algebroid( {u,v,w}[a:u→v,b:u→v,c:v→w,d:w→w] ) defined by
#! 3 objects and 4 generating morphisms
ViewObj( List( SetOfObjects( A ), IsZeroForObjects ) );
#! [ false, false, true ]
IdentityMorphism( A.w );
#! <0:(w) → (w)>
Perform( SetOfGeneratingMorphisms( A ), Display );
#! <0:(u) → (v)>
#! <1*b:(u) → (v)>
#! <0:(v) → (w)>
#! <0:(w) → (w)>
Display( HomomorphismStructureOnObjectsRanks( A ) );
#! [ [ 1, 1, 0 ], [ 0, 1, 0 ], [ 0, 0, 0 ] ]
data_tables[6];
#! fail
HasIsAdmissibleAlgebroid( A );
#! true
IsAdmissibleAlgebroid( A );
#! false
add_A := AdditiveClosure( A );;
IsZeroForObjects( A.w / add_A );
#! true
IsZeroForObjects( DirectSum( A.u / add_A, A.w / add_A ) );
#! false
A_op := OppositeOfObjectFiniteCategory( A );;
ViewObj( List( SetOfObjects( A_op ), IsZeroForObjects ) );
#! [ false, false, true ]
ViewObj( SetOfDefiningLinearRelations( A_op ) );
#! [ [ 1, 0, [ 1 ], [ [ 0 ] ] ], [ 2, 2, [ 1 ], [ [  ] ] ] ]
#! @EndExample

#! If the defining linear relations are not part of the data tables,
#! then the computed relations contain the relation $\mathrm{id}_w = 0$ as well:

#! @Example
A_fail := AlgebroidFromDataTables(
                  Concatenation( data_tables{[ 1 .. 6 ]}, [ fail ] ) );;
Perform( SetOfDefiningLinearRelations( A_fail ), Display );
#! [ 2, 2, [ 1 ], [ [  ] ] ]
#! [ 0, 1, [ 1 ], [ [ 0 ] ] ]
#! [ 0, 2, [ 1 ], [ [ 1, 2 ] ] ]
#! [ 1, 2, [ 1 ], [ [ 2 ] ] ]
#! @EndExample
#! @EndChunk
