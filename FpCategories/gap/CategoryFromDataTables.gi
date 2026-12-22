# SPDX-License-Identifier: GPL-2.0-or-later
# FpCategories: Finitely presented categories by generating quivers and relations
#
# Implementations
#

##
InstallMethod( CategoryFromDataTables,
        "for a record",
        [ IsRecord ],
        
  FunctionWithNamedArguments(
  [
    [ "no_precompiled_code", false ],
    [ "FinalizeCategory", true ],
    [ "set_category_attribute_resolving_functions", false ],
  ],
  function( CAP_NAMED_ARGUMENTS, input_record )
    local known_keys_with_filters, key, filter, C, prop, V, data_tables, C0, s, t;
    
    ## check the keys of the given input record
    known_keys_with_filters :=
      rec( name := IsString,
           range_of_HomStructure := IsCapCategory,
           data_tables := IsList,
           indices_of_generating_morphisms := IsList,
           decomposition_of_all_morphisms := IsList,
           relations := IsList,
           labels := IsList,
           properties := IsList );
    
    for key in RecNames( input_record ) do
        
        if IsBound( known_keys_with_filters.(key) ) then
            
            filter := known_keys_with_filters.(key);
            
            if not filter( input_record.(key) ) then
                
                # COVERAGE_IGNORE_NEXT_LINE
                Error( "The value of the key `", key, "` must lie in the filter ", filter );
                
            fi;
            
        else
            
            # COVERAGE_IGNORE_NEXT_LINE
            Error( "The following record key is not known to `CategoryFromDataTables`: ", key );
            
        fi;
        
    od;
    
    C := CreateCapCategoryWithDataTypes( input_record.name,
                 IsCategoryFromDataTables,
                 IsObjectInCategoryFromDataTables,
                 IsMorphismInCategoryFromDataTables,
                 IsCapCategoryTwoCell,
                 IsBigInt,
                 IsBigInt,
                 fail );
    
    SetIsFiniteCategory( C, true );
    
    for prop in input_record.properties do
        
        Setter( ValueGlobal( prop ) )( C, true );
        
    od;
    
    SetIndicesOfGeneratingMorphisms( C, input_record.indices_of_generating_morphisms );
    SetDecompositionIndicesOfAllMorphisms( C, input_record.decomposition_of_all_morphisms );
    SetSetOfDefiningRelationsAsUnresolvableAttribute( C, input_record.relations );
    
    C!.labels := input_record.labels;
    
    V := input_record.range_of_HomStructure;
    
    SET_RANGE_CATEGORY_Of_HOMOMORPHISM_STRUCTURE( C, V );
    
    data_tables := input_record.data_tables;
    
    SetDataTables( C, data_tables );
    
    C0 := data_tables[1][1];
    
    ## s: C₁ → C₀
    s := data_tables[2][2];
    
    ## t: C₁ → C₀
    t := data_tables[2][3];
    
    SetDefiningTripleOfUnderlyingQuiver( C,
            Triple( C0,
                    Length( IndicesOfGeneratingMorphisms( C ) ),
                    List( IndicesOfGeneratingMorphisms( C ), i -> Pair( s[1 + i], t[1 + i] ) ) ) );
    
    C!.compiler_hints :=
      rec( category_attribute_names :=
           [ "DefiningTripleOfUnderlyingQuiver",
             "IndicesOfGeneratingMorphisms",
             "DecompositionIndicesOfAllMorphisms",
             "SetOfDefiningRelationsAsUnresolvableAttribute",
             "DataTables",
             ] );
    
    if CAP_NAMED_ARGUMENTS.set_category_attribute_resolving_functions then
       
       ## specify the attributes the compiler should fully resolve during compilation
       C!.compiler_hints.category_attribute_resolving_functions :=
       rec( DefiningTripleOfUnderlyingQuiver := { } -> EvalString( DefiningTripleOfUnderlyingQuiverAsENHANCED_SYNTAX_TREE( DefiningTripleOfUnderlyingQuiver( C ) ) ),
            IndicesOfGeneratingMorphisms := { } -> EvalString( IndicesOfGeneratingMorphismsAsENHANCED_SYNTAX_TREE( IndicesOfGeneratingMorphisms( C ) ) ),
            DecompositionIndicesOfAllMorphisms := { } -> EvalString( DecompositionIndicesOfAllMorphismsAsENHANCED_SYNTAX_TREE( DecompositionIndicesOfAllMorphisms( C ) ) ),
            SetOfDefiningRelationsAsUnresolvableAttribute := {} -> EvalString( DecompositionIndicesOfAllMorphismsAsENHANCED_SYNTAX_TREE( SetOfDefiningRelationsAsUnresolvableAttribute( C ) ) ),
            DataTables := { } -> EvalString( DataTablesAsENHANCED_SYNTAX_TREE( DataTables( C ) ) ),
            );
        
    fi;
    
    ##
    AddObjectConstructor( C,
      function( C, obj_index )
        
        return CreateCapCategoryObjectWithAttributes( C,
                       IndexOfObject, obj_index );
        
    end );
    
    ##
    AddObjectDatum( C,
      function( C, obj )
        
        return IndexOfObject( obj );
        
    end );
    
    ##
    AddMorphismConstructor( C,
      function( C, source, mor_index, range )
        
        return CreateCapCategoryMorphismWithAttributes( C,
                       source,
                       range,
                       IndexOfMorphism, mor_index );
        
    end );
    
    ##
    AddMorphismDatum( C,
      function( C, mor )
        
        return IndexOfMorphism( mor );
        
    end );
    
    ##
    AddSetOfObjectsOfCategory( C,
      function( C )
        local C0;
        
        C0 :=  DataTables( C )[1][1];
        
        return List( [ 0 .. C0 - 1 ], i -> CreateObject( C, i ) );
        
    end );
    
    ##
    AddSetOfMorphismsOfFiniteCategory( C,
      function( C )
        local C1;
        
        C1 := DataTables( C )[1][2];
        
        return List( [ 0 .. C1 - 1 ], i -> CreateMorphism( C, i ) );
        
    end );
    
    ##
    AddSetOfGeneratingMorphismsOfCategory( C,
      function( C )
        local mors;
        
        mors := SetOfMorphismsOfFiniteCategory( C );
        
        return List( IndicesOfGeneratingMorphisms( C ), i -> mors[1 + i] );
        
    end );
    
    ##
    AddSetOfDefiningRelationsOfCategory( C,
      function( C )
        
        return SetOfDefiningRelationsAsUnresolvableAttribute( C );
        
    end );
    
    ##
    AddIsWellDefinedForObjects( C,
      function( C, obj )
        local C0, obj_index;
        
        C0 := DataTables( C )[1][1];
        
        obj_index := ObjectDatum( C, obj );
        
        return IsBigInt( obj_index ) and
               obj_index >= 0 and
               obj_index < C0;
        
    end );
    
    ##
    AddIsWellDefinedForMorphisms( C,
      function( C, mor )
        local C1, mor_index;
        
        C1 := DataTables( C )[1][2];
        
        mor_index := MorphismDatum( C, mor );
        
        return IsBigInt( mor_index ) and
               mor_index >= 0 and
               mor_index < C1;
        
    end );
    
    ##
    AddIsEqualForObjects( C,
      function( C, obj_1, obj_2 )
        
        return ObjectDatum( C, obj_1 ) = ObjectDatum( C, obj_2 );
        
    end );
    
    ##
    AddIsEqualForMorphisms( C,
      function( C, mor_1, mor_2 )
        
        return MorphismDatum( C, mor_1 ) = MorphismDatum( C, mor_2 );
        
    end );
    
    ##
    AddIsCongruentForMorphisms( C,
      function( C, mor_1, mor_2 )
        
        return MorphismDatum( C, mor_1 ) = MorphismDatum( C, mor_2 );
        
    end );
    
    ##
    AddIdentityMorphism( C,
      function( C, obj )
        local o;
        
        o := ObjectDatum( C, obj );
        
        return SetOfMorphismsOfFiniteCategory( C )[1 + DataTables( C )[2][1][1 + o]];
        
    end );
    
    ##
    AddPreCompose( C,
      function( C, mor_1, mor_2 )
        local m1, m2;
        
        m1 := MorphismDatum( C, mor_1 );
        m2 := MorphismDatum( C, mor_2 );
        
        return SetOfMorphismsOfFiniteCategory( C )[1 + DataTables( C )[2][4][1 + m1][1 + m2]];
        
    end );
    
    Assert( 0, IsIdenticalObj( V, RangeCategoryOfHomomorphismStructure( V ) ) );
    
    ##
    AddDistinguishedObjectOfHomomorphismStructure( C,
      function( C )
        
        return DistinguishedObjectOfHomomorphismStructure( RangeCategoryOfHomomorphismStructure( C ) );
        
    end );
    
    ##
    AddHomomorphismStructureOnObjects( C,
      function( C, obj_1, obj_2 )
        local V, o1, o2;
        
        V := RangeCategoryOfHomomorphismStructure( C );
        
        o1 := ObjectDatum( C, obj_1 );
        o2 := ObjectDatum( C, obj_2 );
        
        return ObjectConstructor( V,
                       DataTables( C )[2][5][1 + o1][1 + o2] );
        
    end );
    
    ##
    AddHomomorphismStructureOnMorphismsWithGivenObjects( C,
      function( C, source, mor_1, mor_2, range )
        local m1, m2;
        
        m1 := MorphismDatum( C, mor_1 );
        m2 := MorphismDatum( C, mor_2 );
        
        return MorphismConstructor( V,
                       source,
                       DataTables( C )[2][6][1 + m1][1 + m2],
                       range );
        
    end );
    
    ##
    AddInterpretMorphismAsMorphismFromDistinguishedObjectToHomomorphismStructureWithGivenObjects( C,
      function( C, distinguished_object, mor, range )
        local m;
        
        m := MorphismDatum( C, mor );
        
        return MorphismConstructor( V,
                       distinguished_object,
                       DataTables( C )[2][7][1 + m],
                       range );
        
    end );
    
    ##
    AddInterpretMorphismFromDistinguishedObjectToHomomorphismStructureAsMorphism( C,
      function( C, obj_1, obj_2, mor )
        local o1, o2, m;
        
        o1 := ObjectDatum( C, obj_1 );
        o2 := ObjectDatum( C, obj_2 );
        
        m := AsList( mor )[1 + 0];
        
        return SetOfMorphismsOfFiniteCategory( C )[1 + DataTables( C )[2][8][1 + o1][1 + o2][1 + m]];
        
    end );
    
    #if false then
    if CAP_NAMED_ARGUMENTS.no_precompiled_code <> true then
        
        ADD_FUNCTIONS_FOR_CategoryFromDataTablesPrecompiled( C );
        
    fi;
    
    if CAP_NAMED_ARGUMENTS.FinalizeCategory then
        Finalize( C );
    fi;
    
    return C;
    
end ) );

##
InstallMethod( CategoryFromDataTables,
        "for a path category",
        [ IsPathCategory ],
        
  FunctionWithNamedArguments(
  [
    [ "no_precompiled_code", false ],
    [ "FinalizeCategory", true ],
    [ "set_category_attribute_resolving_functions", false ],
  ],
  function( CAP_NAMED_ARGUMENTS, C )
    
    return CategoryFromDataTables(
                   rec( name := Name( C ),
                        range_of_HomStructure := RangeCategoryOfHomomorphismStructure( C ),
                        data_tables := DataTablesOfCategory( C ),
                        indices_of_generating_morphisms := IndicesOfGeneratingMorphismsFromHomStructure( C ),
                        decomposition_of_all_morphisms := DecompositionIndicesOfAllMorphismsFromHomStructure( C ),
                        relations := SetOfDefiningRelations( C ),
                        labels := [ List( SetOfObjects( C ), ObjectLabel ), List( SetOfGeneratingMorphisms( C ), MorphismLabel ) ],
                        properties := ListKnownCategoricalProperties( C ) )
                   : no_precompiled_code := CAP_NAMED_ARGUMENTS.no_precompiled_code,
                     FinalizeCategory := CAP_NAMED_ARGUMENTS.FinalizeCategory,
                     set_category_attribute_resolving_functions := CAP_NAMED_ARGUMENTS.set_category_attribute_resolving_functions );
    
end ) );

##
InstallMethod( CategoryFromDataTables,
        "for a quotient of a path category",
        [ IsQuotientOfPathCategory ],
        
  FunctionWithNamedArguments(
  [
    [ "no_precompiled_code", false ],
    [ "FinalizeCategory", true ],
    [ "set_category_attribute_resolving_functions", false ],
  ],
  function( CAP_NAMED_ARGUMENTS, C )
    
    return CategoryFromDataTables(
                   rec( name := Name( C ),
                        range_of_HomStructure := RangeCategoryOfHomomorphismStructure( C ),
                        data_tables := DataTablesOfCategory( C ),
                        indices_of_generating_morphisms := IndicesOfGeneratingMorphismsFromHomStructure( C ),
                        decomposition_of_all_morphisms := DecompositionIndicesOfAllMorphismsFromHomStructure( C ),
                        relations := SetOfDefiningRelations( C ),
                        labels := [ List( SetOfObjects( C ), o -> ObjectLabel( UnderlyingCell( o ) ) ),
                                List( SetOfGeneratingMorphisms( C ), m -> MorphismLabel( CanonicalRepresentative( m ) ) ) ],
                        properties := ListKnownCategoricalProperties( C ) )
                   : no_precompiled_code := CAP_NAMED_ARGUMENTS.no_precompiled_code,
                     FinalizeCategory := CAP_NAMED_ARGUMENTS.FinalizeCategory,
                     set_category_attribute_resolving_functions := CAP_NAMED_ARGUMENTS.set_category_attribute_resolving_functions );
    
end ) );

##
InstallMethod( CategoryFromDataTables,
        "for a category from nerve data",
        [ IsCategoryFromNerveData ],
        
  FunctionWithNamedArguments(
  [
    [ "no_precompiled_code", false ],
    [ "FinalizeCategory", true ],
    [ "set_category_attribute_resolving_functions", false ],
  ],
  function( CAP_NAMED_ARGUMENTS, C )
    
    return CategoryFromDataTables(
                   rec( name := Name( C ),
                        range_of_HomStructure := RangeCategoryOfHomomorphismStructure( C ),
                        data_tables := DataTablesOfCategory( C ),
                        indices_of_generating_morphisms := IndicesOfGeneratingMorphisms( C ),
                        decomposition_of_all_morphisms := DecompositionIndicesOfAllMorphisms( C ),
                        relations := SetOfDefiningRelations( C ),
                        labels := C!.labels,
                        properties := ListKnownCategoricalProperties( C ) )
                   : no_precompiled_code := CAP_NAMED_ARGUMENTS.no_precompiled_code,
                     FinalizeCategory := CAP_NAMED_ARGUMENTS.FinalizeCategory,
                     set_category_attribute_resolving_functions := CAP_NAMED_ARGUMENTS.set_category_attribute_resolving_functions );
    
end ) );

##
InstallMethodForCompilerForCAP( SetOfObjects,
        "for a category from data tabels",
        [ IsCategoryFromDataTables ],
        
  function( cat )
    
    return SetOfObjectsOfCategory( cat );
    
end );

##
InstallMethodForCompilerForCAP( SetOfGeneratingMorphisms,
        "for a category from data tabels",
        [ IsCategoryFromDataTables ],
        
  function( cat )
    
    return SetOfGeneratingMorphismsOfCategory( cat );
    
end );

##
InstallMethodForCompilerForCAP( SetOfDefiningRelations,
        "for a category from data tabels",
        [ IsCategoryFromDataTables ],
        
  function( cat )
    
    return SetOfDefiningRelationsOfCategory( cat );
    
end );

##
InstallMethod( Size,
        "for a category from data tables",
        [ IsCategoryFromDataTables ],
        
  function( C )
    
    return DataTables( C )[1][2];
    
end );

##
InstallMethodForCompilerForCAP( CreateObject,
        "for a category from data tables and a big integer",
        [ IsCategoryFromDataTables, IsBigInt ],
        
  function( C, o )
    
    return ObjectConstructor( C, o );
    
end );

##
InstallMethod( \/,
        "for a big integer and a category from data tables",
        [ IsBigInt, IsCategoryFromDataTables ],
        
  function( o, C )
    
    return CreateObject( C, o );
    
end );

##
InstallOtherMethodForCompilerForCAP( CreateMorphism,
        "for a category from data tables, two objects therein, and a big integer",
        [ IsCategoryFromDataTables, IsObjectInCategoryFromDataTables, IsBigInt, IsObjectInCategoryFromDataTables ],
        
  function( C, source, m, range )
    
    return MorphismConstructor( C,
                   source,
                   m,
                   range );
    
end );

##
InstallMethod( CreateMorphism,
        "for two objects in a category from data tables and a big integer",
        [ IsObjectInCategoryFromDataTables, IsBigInt, IsObjectInCategoryFromDataTables ],
        
  function( source, m, range )
    
    return CreateMorphism( CapCategory( source ), source, m, range );
    
end );

##
InstallMethodForCompilerForCAP( CreateMorphism,
        "for a category from data tables and a big integer",
        [ IsCategoryFromDataTables, IsBigInt ],
        
  function( C, m )
    local data_tables, s, t;
    
    data_tables := DataTables( C );
    
    s := data_tables[2][2];
    t := data_tables[2][3];
    
    return CreateMorphism( C,
                   CreateObject( C, s[1 + m] ),
                   m,
                   CreateObject( C, t[1 +  m] ) );
    
end );

##
InstallMethod( \/,
        "for a string and a category from data tables",
        [ IsString, IsCategoryFromDataTables ],
        
  function( name, C )
    local labels;
    
    labels := C!.labels;
    
    if name in labels[1] then
        return CreateObject( C, -1 + SafePosition( labels[1], name ) );
    elif name in labels[2] then
        return CreateMorphism( C, IndicesOfGeneratingMorphisms( C )[SafePosition( labels[2], name )] );
    elif name[1] in [ '0', '1', '2', '3', '4', '5', '6', '7', '8', '9' ] then
        return CreateMorphism( C, Int( name ) );
    fi;
    
    Error( "no object or morphism of name ", name, "\n" );
    
end );

#= comment for Julia
INSTALL_DOT_METHOD( IsCategoryFromDataTables );
# =#

##
InstallOtherMethod( CategoryFromNerveData,
        "for a category from data tables",
        [ IsCategoryFromDataTables ],
        
  FunctionWithNamedArguments(
  [
    [ "no_precompiled_code", false ],
    [ "FinalizeCategory", true ],
  ],
  function( CAP_NAMED_ARGUMENTS, C )
    
    return CategoryFromNerveData(
                   rec( name := Name( C ),
                        nerve_data := NerveTruncatedInDegree2Data( C ),
                        indices_of_generating_morphisms := IndicesOfGeneratingMorphismsFromHomStructure( C ),
                        decomposition_of_all_morphisms := DecompositionIndicesOfAllMorphisms( C ),
                        relations := SetOfDefiningRelations( C ),
                        labels := C!.labels,
                        properties := ListKnownCategoricalProperties( C ) )
                   : no_precompiled_code := CAP_NAMED_ARGUMENTS.no_precompiled_code,
                     FinalizeCategory := CAP_NAMED_ARGUMENTS.FinalizeCategory );
    
end ) );

##
InstallMethod( OppositeOfObjectFiniteCategory,
        "for a category from data tables",
        [ IsCategoryFromDataTables ],
        
  function( C )
    local C_from_nerve, Cop, C_op;
    
    C_from_nerve := CategoryFromNerveData( C );
    
    Cop := CallFuncListAtRuntime( OppositeOfObjectFiniteCategory, [ C_from_nerve ] );
    
    C_op := CallFuncListAtRuntime( CategoryFromDataTables, [ Cop ] );
    
    SetOppositeOfObjectFiniteCategory( C_op, C );

    return C_op;
    
end );

##
InstallOtherMethod( CreateFunctor,
        "for a category from data tables, two lists, and a category",
        [ IsCategoryFromDataTables, IsList, IsList, IsCapCategory ],
        
  function( C, imgs_of_objs, imgs_of_gmors, D )
    local F;
    
    F := CapFunctor( Concatenation( "Functor from ", Name( C ), " -> ", Name( D ) ), C, D );
    
    AddObjectFunction( F,
      function ( obj )
        
        return imgs_of_objs[1 + IndexOfObject( obj )];
        
    end );
    
    AddMorphismFunction( F,
      function ( F_s, mor, F_t )
        
        return PreComposeList( D, F_s, imgs_of_gmors{1 + DecompositionOfMorphismInFinitelyGeneratedCategory( C, mor )}, F_t );
        
    end );
    
    return F;
    
end );

##
InstallOtherMethod( DecompositionIndicesOfMorphism,
        "for a category from data tables and a morphism therein",
        [ IsCategoryFromDataTables, IsMorphismInCategoryFromDataTables ],
        
  function( C, mor )
    local s, t;
    
    #% CAP_JIT_DROP_NEXT_STATEMENT
    if not IsIdenticalObj( C, CapCategory( mor ) ) then
        Error( "`mor` is not a morphism in the category `C`\n" );
    fi;
    
    s := IndexOfObject( Source( mor ) );
    t := IndexOfObject( Target( mor ) );
    
    return DecompositionIndicesOfAllMorphisms( C )[1 + t][1 + s][1 + HomStructure( mor )(0)];
    
end );

##
InstallMethod( DecompositionOfMorphismInCategory,
        "for a morphism in a category from data tables",
        [ IsMorphismInCategoryFromDataTables ],
        
  function( mor )
    local C, dec;
    
    C := CapCategory( mor );
    
    dec := SetOfGeneratingMorphisms( C ){1 + DecompositionIndicesOfMorphism( C, mor )};
    
    if ForAny( dec, IsEqualToIdentityMorphism ) then
        Error( "one of the generating morphisms is an identity morphism\n" );
    fi;
    
    return dec;
    
end );

##
InstallOtherMethod( OppositeMorphismInOppositeCategoryFromDataTables,
        "for a category from data tables and a morphism therein",
        [ IsCategoryFromDataTables, IsCategoryFromDataTables, IsMorphismInCategoryFromDataTables ],
        
  function( C_op, C, mor )
    local s, t;
    
    #% CAP_JIT_DROP_NEXT_STATEMENT
    if not IsIdenticalObj( C, CapCategory( mor ) ) then
        Error( "`mor` is not a morphism in the category `C`\n" );
    fi;
    
    #% CAP_JIT_DROP_NEXT_STATEMENT
    if not IsIdenticalObj( C_op, OppositeOfObjectFiniteCategory( C ) ) then
        Error( "the opposite category of `C` is not the category `C_op`\n" );
    fi;
    
    s := IndexOfObject( Source( mor ) );
    t := IndexOfObject( Target( mor ) );
    
    ## the i-th generating morphism of C_op is the opposite of the i-th generating morphism of C
    return PreComposeList( C_op,
                   SetOfObjects( C_op )[1 + t],
                   SetOfGeneratingMorphisms( C_op ){1 + Reversed( DecompositionOfMorphismInFinitelyGeneratedCategory( C, mor ) )},
                   SetOfObjects( C_op )[1 + s] );
    
end );

##
InstallMethod( OppositeMorphismInOppositeCategoryFromDataTables,
        "for a morphism in a category from data tables",
        [ IsMorphismInCategoryFromDataTables ],
        
  function( mor )
    local C, C_op;
    
    C := CapCategory( mor );
    
    C_op := OppositeOfObjectFiniteCategory( C );
    
    return CallFuncListAtRuntime( OppositeMorphismInOppositeCategoryFromDataTables, [ C_op, C, mor ] );
    
end );

##
InstallMethodForCompilerForCAP( ExtendFunctorToFpCategoryData,
        "for a two categories and a pair of functions",
        [ IsCategoryFromDataTables, IsList, IsCapCategory ],
        
  function( FQ, pair_of_funcs, category )
    local functor_on_objects, functor_on_morphisms,
          extended_functor_on_objects, extended_functor_on_morphisms;
    
    functor_on_objects := pair_of_funcs[1];
    functor_on_morphisms := pair_of_funcs[2];
    
    ## the code below is the doctrine-specific ur-algorithm for categories
    
    extended_functor_on_objects :=
      function( objFQ )
        local objQ;
        
        objQ := ObjectDatum( FQ, objFQ );
        
        return functor_on_objects( 1 + objQ );
        
    end;
    
    extended_functor_on_morphisms :=
      function( source, morFQ, target )
        local s, t, m, arrows;
        
        s := ObjectDatum( FQ, Source( morFQ ) );
        t := ObjectDatum( FQ, Target( morFQ ) );
        
        ## the position of morFQ in Hom(s,t)
        m := DataTables( FQ )[2][7][1 + MorphismDatum( FQ, morFQ )][1];
        
        ## the table is indexed by the target first
        arrows := DecompositionIndicesOfAllMorphisms( FQ )[1 + t][1 + s][1 + m];
        
        return PreComposeList( category,
                       source,
                       List( arrows, morQ -> functor_on_morphisms( 1 + morQ ) ),
                       target );
        
    end;
    
    return Triple( FQ,
                   Pair( extended_functor_on_objects, extended_functor_on_morphisms ),
                   category );
    
end );

####################################
#
# View, Print, and Display methods:
#
####################################

##
InstallMethod( ViewString,
        "for an object in a category from data tables",
        [ IsObjectInCategoryFromDataTables ],
        
  function( obj )
    
    return Concatenation( "<(", CapCategory( obj )!.labels[1][1 + IndexOfObject( obj )], ")>" );
    
end );

##
InstallMethod( ViewString,
        "for a morphism in a category from data tables",
        [ IsMorphismInCategoryFromDataTables ],
        
  function( mor )
    local C, labels, s, t, i, pos;
    
    C := CapCategory( mor );
    
    labels := C!.labels;
    
    s := IndexOfObject( Source( mor ) );
    t := IndexOfObject( Target( mor ) );
    
    i := IndexOfMorphism( mor );
    
    pos := Position( IndicesOfGeneratingMorphisms( C ), i );
    
    if IsInt( pos ) then
        pos := labels[2][pos];
    else
        pos := Position( DataTables( C )[2][1], i );
        if IsInt( pos ) then
            pos := labels[1][pos];
        else
            pos := JoinStringsWithSeparator(
                           List( CallFuncListAtRuntime( DecompositionOfMorphismInFinitelyGeneratedCategory, [ C, mor ] ), i -> labels[2][1 + i] ),
                           "*" );
        fi;
    fi;
    
    return Concatenation(
                   "(", labels[1][1 + s], ")",
                   "-[(", pos, ")]->",
                   "(", labels[1][1 + t], ")" );
    
end );

##
InstallMethod( PrintObj,
        "for an object in a category from data tables",
        [ IsObjectInCategoryFromDataTables ],
        
  function( obj )
    
    ViewObj( obj );
    
end );

##
InstallMethod( PrintObj,
        "for a morphism in a category from data tables",
        [ IsMorphismInCategoryFromDataTables ],
        
  function( mor )
    
    ViewObj( mor );
    
end );

##
InstallMethod( PrintString,
        "for an object in a category from data tables",
        [ IsObjectInCategoryFromDataTables ],
        
  ViewString );

##
InstallMethod( PrintString,
        "for a morphism in a category from data tables",
        [ IsMorphismInCategoryFromDataTables ],
        
  ViewString );

##
InstallMethod( DisplayString,
        "for an object in a category from data tables",
        [ IsObjectInCategoryFromDataTables ],
        
  function( obj )
    
    return Concatenation( ViewString( obj ), "\n" );
    
end );

##
InstallMethod( DisplayString,
        "for a morphism in a category from data tables",
        [ IsMorphismInCategoryFromDataTables ],
        
  function( mor )
    
    return Concatenation( ViewString( mor ), "\n" );
    
end );

##
InstallMethod( LaTeXOutput,
        "for an object in a category from data tables",
        [ IsObjectInCategoryFromDataTables ],
        
  function( obj )
    
    return String( IndexOfObject( obj ) );
    
end );

##
InstallMethod( LaTeXOutput,
        "for a morphism in a category from data tables",
        [ IsMorphismInCategoryFromDataTables ],
        
  function( mor )
    local s;
    
    s := String( IndexOfMorphism( mor ) );
    
    if ValueOption( "OnlyDatum" ) = true then
        
        return s;
        
    fi;
    
    return Concatenation(
                   "{", LaTeXOutput( Source( mor ) ), "}",
                   "-\\left[{", s, "}\\right]\\rightarrow",
                   "{", LaTeXOutput( Target( mor ) ), "}" );
    
end );
