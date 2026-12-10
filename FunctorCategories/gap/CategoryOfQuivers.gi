# SPDX-License-Identifier: GPL-2.0-or-later
# FunctorCategories: Categories of functors
#
# Implementations
#

##
InstallOtherMethodForCompilerForCAP( CreateQuiver,
        "for a category of quivers and a triple",
        [ IsCategoryOfQuivers, IsList ],
        
  function ( category_of_quivers, triple )
    
    #% CAP_JIT_DROP_NEXT_STATEMENT
    Assert( 0, Length( triple ) = 3 and IsList( triple[3] ) and ForAll( triple[3], IsList ) );
    
    return ObjectConstructor( category_of_quivers, triple );
    
end );

##
InstallMethod( CreateQuiver,
        "for a category of quivers, an integer, and a list of pairs of integers",
        [ IsCategoryOfQuivers, IsBigInt, IsList ],
        
  function ( category_of_quivers, n, arrows )
    local arr;
    
    if ForAll( arrows, IsBigInt ) then
        Assert( 0, IsEvenInt( Length( arrows ) ) );
        arr := List( [ 1 .. QuoInt( Length( arrows ), 2 ) ], i -> Pair( arrows[2 * i - 1], arrows[2 * i] ) );
    else
        arr := arrows;
    fi;
    
    return CreateQuiver( category_of_quivers,
                   Triple( n, BigInt( Length( arr ) ), arr ) );
    
end );

##
InstallOtherMethodForCompilerForCAP( CreateQuiverMorphism,
        "for a category of quivers, two objects in a category of quivers, and a pair",
        [ IsCategoryOfQuivers, IsObjectInCategoryOfQuivers, IsList, IsObjectInCategoryOfQuivers ],
        
  function ( category_of_quivers, source, images, range )
    
    return MorphismConstructor( category_of_quivers, source, images, range );
    
end );

##
InstallMethod( CreateQuiverMorphism,
        "for two objects in a category of quivers and two lists",
        [ IsObjectInCategoryOfQuivers, IsList, IsList, IsObjectInCategoryOfQuivers ],
        
  function ( source, images_of_vertices, images_of_arrows, range )
    
    return CreateQuiverMorphism( CapCategory( source ), source, Pair( images_of_vertices, images_of_arrows ), range );
    
end );

##
InstallMethod( CategoryOfQuiversEnrichedOver,
        "for a category of sekelal finite sets",
        [ IsSkeletalCategoryOfFiniteSets ],
        
  FunctionWithNamedArguments(
  [
    [ "no_precompiled_code", false ],
    [ "FinalizeCategory", true ],
  ],
  function ( CAP_NAMED_ARGUMENTS, category_of_skeletal_finsets )
    local name, category_filter, category_object_filter, category_morphism_filter,
          object_datum_type, object_constructor, object_datum,
          morphism_datum_type, morphism_constructor, morphism_datum,
          F, F_hat,
          modeling_tower_object_constructor, modeling_tower_object_datum,
          modeling_tower_morphism_constructor, modeling_tower_morphism_datum,
          Quivers;
    
    ##
    name := Concatenation( "CategoryOfQuiversEnrichedOver( ", Name( category_of_skeletal_finsets ), " )" );
    
    ##
    category_filter := IsCategoryOfQuivers;
    category_object_filter := IsObjectInCategoryOfQuivers;
    category_morphism_filter := IsMorphismInCategoryOfQuivers;
    
    ##
    object_datum_type :=
      CapJitDataTypeOfNTupleOf( 3,
              IsBigInt,
              IsBigInt,
              CapJitDataTypeOfListOf(
                      CapJitDataTypeOfNTupleOf( 2,
                              IsBigInt,
                              IsBigInt ) ) );
    
    object_constructor :=
        { Quivers, triple } -> CreateCapCategoryObjectWithAttributes( Quivers,
                                    DefiningTripleOfQuiverEnrichedOverSkeletalFinSets, triple );
    
    object_datum := { Quivers, o } -> DefiningTripleOfQuiverEnrichedOverSkeletalFinSets( o );
    
    ##
    morphism_datum_type :=
      CapJitDataTypeOfNTupleOf( 2,
              CapJitDataTypeOfListOf( IsBigInt ),
              CapJitDataTypeOfListOf( IsBigInt ) );
    
    morphism_constructor :=
        { Quivers, source, images, range } ->
                CreateCapCategoryMorphismWithAttributes( Quivers,
                        source,
                        range,
                        DefiningPairOfQuiverMorphismEnrichedOverSkeletalFinSets, images );
    
    morphism_datum := { Quivers, m } -> DefiningPairOfQuiverMorphismEnrichedOverSkeletalFinSets( m );
    
    ## building the categorical tower:
    
    F := PathCategory( QuiverOfCategoryOfQuivers : range_of_HomStructure := category_of_skeletal_finsets, FinalizeCategory := true );
    
    F := CallFuncListAtRuntime( CategoryFromDataTables, [ F ] : set_category_attribute_resolving_functions := true, FinalizeCategory := true );
    
    F_hat := FiniteCocompletion( F
                #= comment for Julia (this named-arg is not yet supported)
                : FinalizeCategory := true
                # =#
                );
    
    Assert( 0, IsIdenticalObj( RangeCategoryOfHomomorphismStructure( F ), category_of_skeletal_finsets ) );
    
    ## from the raw object data to the object in the modeling category
    modeling_tower_object_constructor :=
      function( Quivers, triple )
        local F_hat, PSh, sFinSets, V, A, arrows, s, t;
        
        F_hat := ModelingCategory( Quivers );
        
        PSh := ModelingCategory( F_hat );
        
        sFinSets := Target( PSh );
        
        V := ObjectConstructor( sFinSets, triple[1] );
        
        A := ObjectConstructor( sFinSets, triple[2] );
        
        arrows := triple[3];
        
        s := MorphismConstructor( sFinSets, A, List( arrows, a -> a[1] ), V );
        
        t := MorphismConstructor( sFinSets, A, List( arrows, a -> a[2] ), V );
        
        return ObjectConstructor( F_hat,
                       ObjectConstructor( PSh, Pair( [ V, A ], [ s, t ] ) ) );
        
    end;
    
    ## from the object in the modeling category to the raw object data
    modeling_tower_object_datum :=
      function( Quivers, obj )
        local F_hat, PSh, F, values_of_functor;
        
        F_hat := ModelingCategory( Quivers );
        
        PSh := ModelingCategory( F_hat );
        
        F := ObjectDatum( F_hat, obj );
        
        values_of_functor := ObjectDatum( PSh, F );
        
        return Triple( Cardinality( values_of_functor[1][1] ),
                       Cardinality( values_of_functor[1][2] ),
                       ListN( AsList( values_of_functor[2][1] ), AsList( values_of_functor[2][2] ), { s, t } -> Pair( s, t ) ) );
        
    end;
    
    ## from the raw morphism data to the morphism in the modeling category
    modeling_tower_morphism_constructor :=
      function( Quivers, source, images, range )
        local F_hat, PSh, sFinSets, S, T, Sobj, Tobj;
        
        F_hat := ModelingCategory( Quivers );
        
        PSh := ModelingCategory( F_hat );
        
        sFinSets := Target( PSh );
        
        S := ObjectDatum( F_hat, source );
        T := ObjectDatum( F_hat, range );
        
        Sobj := ObjectDatum( PSh, S )[1];
        Tobj := ObjectDatum( PSh, T )[1];
        
        return MorphismConstructor( F_hat,
                       source,
                       MorphismConstructor( PSh,
                               S,
                               [ MorphismConstructor( sFinSets, Sobj[1], images[1], Tobj[1] ),
                                 MorphismConstructor( sFinSets, Sobj[2], images[2], Tobj[2] ) ],
                               T ),
                       range );
        
    end;
    
    ## from the morphism in the modeling category to the raw morphism data
    modeling_tower_morphism_datum :=
      function( Quivers, mor )
        local F_hat, PSh, eta, values_on_all_objects;
        
        F_hat := ModelingCategory( Quivers );
        
        PSh := ModelingCategory( F_hat );
        
        eta := MorphismDatum( F_hat, mor );
        
        values_on_all_objects := MorphismDatum( PSh, eta );
        
        return Pair( AsList( values_on_all_objects[1] ), AsList( values_on_all_objects[2] ) );
        
    end;
    
    ##
    Quivers :=
      ReinterpretationOfCategory( F_hat,
              rec( name := name,
                   category_filter := category_filter,
                   category_object_filter := category_object_filter,
                   category_morphism_filter := category_morphism_filter,
                   object_datum_type := object_datum_type,
                   morphism_datum_type := morphism_datum_type,
                   object_constructor := object_constructor,
                   object_datum := object_datum,
                   morphism_constructor := morphism_constructor,
                   morphism_datum := morphism_datum,
                   modeling_tower_object_constructor := modeling_tower_object_constructor,
                   modeling_tower_object_datum := modeling_tower_object_datum,
                   modeling_tower_morphism_constructor := modeling_tower_morphism_constructor,
                   modeling_tower_morphism_datum := modeling_tower_morphism_datum,
                   only_primitive_operations := true )
              : FinalizeCategory := false );
    
    SetUnderlyingCategory( Quivers, F );
    
    Append( Quivers!.compiler_hints.category_attribute_names,
            [ "UnderlyingCategory",
              ] );
    
    if CAP_NAMED_ARGUMENTS.no_precompiled_code <> true then
        ADD_FUNCTIONS_FOR_FinQuiversPrecompiled( Quivers );
        ADD_FUNCTIONS_FOR_FinQuiversAsCCCPrecompiled( Quivers );
    fi;
    
    if CAP_NAMED_ARGUMENTS.FinalizeCategory = true then
        Finalize( Quivers );
    fi;
    
    return Quivers;
    
end ) );

##
BindGlobal( "FinQuivers",
         CategoryOfQuiversEnrichedOver( SkeletalFinSets ) );

FinQuivers!.Name := "FinQuivers";

##
InstallMethod( CreateQuiver,
        "for an integer, and a list of pairs of integers",
        [ IsBigInt, IsList ],
        
  function ( n, arrows )
    
    return CreateQuiver( FinQuivers, n, arrows );
    
end );

##
InstallMethod( Arrows,
        "for an object in a category of quivers",
        [ IsObjectInCategoryOfQuivers ],
        
  function ( quiver )
    
    return ObjectDatum( quiver )[3];
    
end );

##
InstallMethod( Subobject,
        "for an object in a category of quivers and two lists",
        [ IsObjectInCategoryOfQuivers, IsList, IsList ],
        
  function ( quiver, images_of_vertices, images_of_arrows )
    local arrows, arrows_as_pairs, vertices, source, subquiver;
    
    arrows := DuplicateFreeList( images_of_arrows );
    
    arrows_as_pairs := Arrows( quiver ){1 + arrows};
    
    vertices := AsList( quiver.V ){1 + Set( Concatenation( images_of_vertices, Concatenation( arrows_as_pairs ) ) )};
    
    source := CreateQuiver( CapCategory( quiver ),
                      Length( vertices ),
                      List( arrows_as_pairs, a -> -1 + [ BigInt( SafePosition( vertices, a[1] ) ), BigInt( SafePosition( vertices, a[2] ) ) ] ) );
    
    subquiver := CreateQuiverMorphism( source, vertices, arrows, quiver );
    
    Assert( 2, IsMonomorphism( subquiver ) );
    SetIsMonomorphism( subquiver, true );
    
    return subquiver;
    
end );

##
InstallMethod( Subobject,
        "for an object in a category of quivers and a list",
        [ IsObjectInCategoryOfQuivers, IsList ],
        
  function ( quiver, images_of_arrows )
    
    return Subobject( quiver, [ ], images_of_arrows );
    
end );

##
InstallMethod( EmbeddingOfUnderlyingCategory,
        "for a category of quivers",
        [ IsCategoryOfQuivers ],
        
  function ( category_of_quivers )
    local Y, U;
    
    Y := YonedaEmbedding( UnderlyingCategory( category_of_quivers ) );
    
    U := CapFunctor( "UnwrappingFunctor", RangeOfFunctor( Y ), category_of_quivers );
    
    AddObjectFunction( U,
            F -> CreateQuiver( category_of_quivers, Triple( Cardinality( F.V ), Cardinality( F.A ), ListN( AsList( F.s ), AsList( F.t ), { s, t } -> Pair( s, t ) ) ) ) );
    
    AddMorphismFunction( U,
            { source, eta, range } -> CreateQuiverMorphism( category_of_quivers, source, Pair( AsList( eta.V ), AsList( eta.A ) ), range ) );
    
    return PreCompose( Y, U );
    
end );

##
InstallOtherMethod( \/,
        "for a string and a category of quivers",
        [ IsString, IsCategoryOfQuivers ],
        
  function ( name, category_of_quivers )
    local C, Y, c, Yc;
    
    C := UnderlyingCategory( category_of_quivers );
    
    Y := EmbeddingOfUnderlyingCategory( category_of_quivers );
    
    c := name / C;
    
    Yc := CallFuncListAtRuntime( ApplyFunctor, [ Y, c ] );
    
    if IsObjectInCategoryOfQuivers( Yc ) then
        
        SetIsProjective( Yc, true );
        
    elif IsMorphismInCategoryOfQuivers( Yc ) then
        
        if CanCompute( category_of_quivers, "IsMonomorphism" ) then
            IsMonomorphism( Yc );
        fi;
        
        if CanCompute( category_of_quivers, "IsEpimorphism" ) then
            IsEpimorphism( Yc );
        fi;
        
        ## split mono/epi are preserved by any functor and reflected by fully faithful functors
        
        if CanCompute( C, "IsSplitMonomorphism" ) then
            SetIsSplitMonomorphism( Yc, IsSplitMonomorphism( c ) );
        fi;
        
        if CanCompute( C, "IsSplitEpimorphism" ) then
            SetIsSplitEpimorphism( Yc, IsSplitEpimorphism( c ) );
        fi;
        
        ## IsIsomorphism = IsSplitMonomorphism and IsSplitEpimorphism
        ## we add this here in case the logic is deactivated:
        if CanCompute( C, "IsIsomorphism" ) then
            SetIsIsomorphism( Yc, IsIsomorphism( c ) );
        fi;
        
    fi;
    
    return Yc;
    
end );

##
InstallOtherMethod( \/,
        "for a string and an object in a category of quivers",
        [ IsString, IsObjectInCategoryOfQuivers ],
        
  function ( name, quiver )
    local datum, n, m, arrows;
    
    datum := ObjectDatum( quiver );
    
    n := datum[1];
    
    m := datum[2];
    
    arrows := datum[3];
    
    if name = "V" then
        return FinSet( n );
    elif name = "A" then
        return FinSet( Length( arrows ) );
    elif name = "s" then
        return MapOfFinSets( FinSet( m ), List( arrows, a -> a[1] ), FinSet( n ) );
    elif name = "t" then
        return MapOfFinSets( FinSet( m ), List( arrows, a -> a[2] ), FinSet( n ) );
    fi;
    
    Error( "the quiver has no component with the name \"", name, "\"\n" );
    
end );

##
InstallOtherMethod( \/,
        "for a string and a morphism in a category of quivers",
        [ IsString, IsMorphismInCategoryOfQuivers ],
        
  function ( name, mor )
    local datum;
    
    datum := MorphismDatum( mor );
    
    if name = "V" then
        return MapOfFinSets( Source( mor ).V, datum[1], Target( mor ).V );
    elif name = "A" then
        return MapOfFinSets( Source( mor ).A, datum[2], Target( mor ).A );
    fi;
    
    Error( "the quiver morphism has no component with the name \"", name, "\"\n" );
    
end );

#= comment for Julia
INSTALL_DOT_METHOD( IsCategoryOfQuivers );
INSTALL_DOT_METHOD( IsObjectInCategoryOfQuivers );
INSTALL_DOT_METHOD( IsMorphismInCategoryOfQuivers );

##
MakeShowable( [ "image/svg+xml" ], IsObjectInCategoryOfQuivers );
MakeShowable( [ "image/svg+xml" ], IsMorphismInCategoryOfQuivers and IsMonomorphism );
# =#

##
InstallOtherMethod( DotVertexLabelledDigraph,
        "for an object in a category of quivers",
        [ IsObjectInCategoryOfQuivers ],
        
  function ( quiver )
    local str, arrows, i;
    
    # Copied from DotVertexLabeledDigraph() at Digraphs/gap/display.gi
    str := "//dot\n";
    
    Append( str, "digraph quiver{\n" );
    Append( str, "rankdir=\"LR\"\n" );
    Append( str, "minlen=0\n" );
    Append( str, "node [shape=circle width=0 height=0 fontsize=12 margin=0.01 fontname=\"DejaVu Serif,serif\"]\n" );
    Append( str, "edge [arrowsize=0.5 fontsize=10 fontname=\"DejaVu Serif,serif\"]\n" );
    
    for i in AsList( quiver.V ) do
        Append( str, String( i ) );
        Append( str, " [label=\"" );
        Append( str, String( i ) );
        Append( str, "\"]\n" );
    od;
    
    arrows := Arrows( quiver );
    
    for i in AsList( quiver.A ) do
        ## https://graphviz.org/docs/attrs/fontsize/
        Append( str,
                Concatenation(
                        String( arrows[1 + i][1] ),
                        " -> ",
                        String( arrows[1 + i][2] ),
                        " [label=\"",
                        String( i ),
                        "\"]\n" ) );
    od;
    
    Append( str, "}\n" );
    
    return str;
    
end );

##
InstallOtherMethod( DotVertexLabelledDigraph,
        "for a monomorphism in a category of quivers",
        [ IsMorphismInCategoryOfQuivers ],
        
  function ( monomorphism )
    local quiver, vertices, arrows, str, arrows_as_pairs, i;
    
    Assert( 0, IsMonomorphism( monomorphism ) );
    
    quiver := Target( monomorphism );
    
    vertices := AsList( monomorphism.V );
    arrows := AsList( monomorphism.A );
    
    # Copied from DotVertexLabeledDigraph() at Digraphs/gap/display.gi
    str := "//dot\n";
    
    Append( str, "digraph subquiver{\n" );
    Append( str, "rankdir=\"LR\"\n" );
    Append( str, "minlen=0\n" );
    Append( str, "node [shape=circle width=0 height=0 fontsize=12 margin=0.01 fontname=\"DejaVu Serif,serif\"]\n" );
    Append( str, "edge [arrowsize=0.5 fontsize=10 fontname=\"DejaVu Serif,serif\"]\n" );
    
    for i in AsList( quiver.V ) do
        Append( str, String( i ) );
        Append( str, " [label=\"" );
        Append( str, String( i ) );
        Append( str, "\"" );
        if not i in vertices then
            ## https://graphviz.org/doc/info/colors/
            Append( str, " fontcolor=\"azure3\"" );
            Append( str, " color=\"azure3\"" );
        fi;
        Append( str, "]\n" );
    od;
    
    arrows_as_pairs := Arrows( quiver );
    
    for i in AsList( quiver.A ) do
        ## https://graphviz.org/docs/attrs/fontsize/
        Append( str,
                Concatenation(
                        String( arrows_as_pairs[1 + i][1] ),
                        " -> ",
                        String( arrows_as_pairs[1 + i][2] ),
                        " [label=\"",
                        String( i ),
                        "\"" ) );
        if not i in arrows then
            Append( str, " fontcolor=\"azure3\"" );
            Append( str, " color=\"azure3\"" );
        fi;
        Append( str, "]\n" );
    od;
    
    Append( str, "}\n" );
    
    return str;
    
end );

##
InstallMethod( SvgString,
        "for a cell in a category of quivers",
        [ IsCellInCategoryOfQuivers ],
        
  function ( cell )
    
    return DotToSVG( DotVertexLabelledDigraph( cell ) );
    
end );

####################################
#
# View, Print, Display and LaTeX methods:
#
####################################

##
InstallMethod( DisplayString,
        "for an object in a category of quivers",
        [ IsObjectInCategoryOfQuivers ],
        
  function ( quiver )
    local datum, arrows;
    
    datum := ObjectDatum( quiver );
    
    arrows := datum[3];
    
    return Concatenation( "( ", PrintString( FinSet( datum[1] ) ), ", {",
           JoinStringsWithSeparator( List( [ 1 .. datum[2] ], i -> Concatenation( " ", String( -1 + i ), " := ", String( arrows[i] ) ) ), "," ), " } )\n" );
    
end );

##
InstallMethod( DisplayString,
        "for a morphism in a category of quivers",
        [ IsMorphismInCategoryOfQuivers ],
        
  function ( mor )
    local F;

    F := UnderlyingCategory( CapCategory( mor ) );
    
    return Concatenation(
            "Image of ", ViewString( F.V ), ":\n",
            DisplayString( mor.V ),
            "\nImage of ", ViewString( F.A ), ":\n",
            DisplayString( mor.A ),
            "\nA morphism in ", Name( CapCategory( mor ) ), " given by the above data\n" );
    
end );
