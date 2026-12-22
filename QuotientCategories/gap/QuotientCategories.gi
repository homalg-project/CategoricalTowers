# SPDX-License-Identifier: GPL-2.0-or-later
# QuotientCategories: Quotient categories
#
# Implementations
#

##
InstallValue( CAP_INTERNAL_METHOD_NAME_LIST_FOR_QUOTIENT_CATEGORY,
  [# IsCapCategory
   "IdentityMorphism",
   "IsEndomorphism",
   "IsEqualForMorphisms",
   "IsEqualForObjects",
   "IsEqualForCacheForMorphisms",
   "IsEqualForCacheForObjects",
   "IsEqualToIdentityMorphism",
   "IsEqualToZeroMorphism",
   "PostCompose",
   "PreCompose",
   "IsWellDefinedForObjects",
   "IsWellDefinedForMorphisms",
   
   # IsAbCategory
   "AdditionForMorphisms",
   "AdditiveInverseForMorphisms",
   "SubtractionForMorphisms",
   "ZeroMorphism",
   #"MultiplyWithElementOfCommutativeSemiringForMorphisms",
   
   # IsCartesianCategory
   "DirectProduct",
   "ProjectionInFactorOfDirectProductWithGivenDirectProduct",
   "UniversalMorphismIntoDirectProductWithGivenDirectProduct",
   "TerminalObject",
   "UniversalMorphismIntoTerminalObjectWithGivenTerminalObject",
   
   # IsCocartesianCategory
   "Coproduct",
   "InjectionOfCofactorOfCoproductWithGivenCoproduct",
   "UniversalMorphismFromCoproductWithGivenCoproduct",
   "InitialObject",
   "UniversalMorphismFromInitialObjectWithGivenInitialObject",
   
   # IsAdditiveCategory
   "ComponentOfMorphismFromDirectSum",
   "ComponentOfMorphismIntoDirectSum",
   "DirectSum",
   "DirectSumCodiagonalDifference",
   "DirectSumDiagonalDifference",
   "DirectSumFunctorialWithGivenDirectSums",
   "DirectSumProjectionInPushout",
   "InjectionOfCofactorOfDirectSum",
   "InjectionOfCofactorOfDirectSumWithGivenDirectSum",
   "IsomorphismFromCoproductToDirectSum",
   "IsomorphismFromDirectProductToDirectSum",
   "IsomorphismFromDirectSumToCoproduct",
   "IsomorphismFromDirectSumToDirectProduct",
   "MorphismBetweenDirectSumsWithGivenDirectSums",
   "ProjectionInFactorOfDirectSum",
   "ProjectionInFactorOfDirectSumWithGivenDirectSum",
   "UniversalMorphismFromDirectSum",
   "UniversalMorphismFromDirectSumWithGivenDirectSum",
   "UniversalMorphismIntoDirectSum",
   "UniversalMorphismIntoDirectSumWithGivenDirectSum",
   "UniversalMorphismFromZeroObject",
   "UniversalMorphismFromZeroObjectWithGivenZeroObject",
   "UniversalMorphismIntoZeroObject",
   "UniversalMorphismIntoZeroObjectWithGivenZeroObject",
   "ZeroObject",
   "ZeroObjectFunctorial",
   ] );

##
InstallMethod( QuotientCategory,
        [ IsRecord ],
        
  FunctionWithNamedArguments(
  [
    [ "FinalizeCategory", true ],
    [ "overhead", true ],
  ],
  function( CAP_NAMED_ARGUMENTS, record )
    local congruence_func, ambient_cat, name, category_filter, category_object_filter, category_morphism_filter,
          object_constructor, object_datum, morphism_constructor, morphism_datum,
          create_func_bool, create_func_object, create_func_morphism,
          list_of_operations_to_install, commutative_semiring,
          properties, supports_empty_limits, quotient_cat;
    
    if not IsBound( record.congruence_func ) then
        Error( "the record passed to the category constructor 'QuotientCategory' is missing a component 'congruence_func'!\n" );
    fi;
    
    if not IsBound( record.nr_arguments_of_congruence_func ) then
        Error( "the record passed to the category constructor 'QuotientCategory' is missing a component 'nr_arguments_of_congruence_func'!\n" );
    fi;
    
    record := ShallowCopy( record );
    
    ambient_cat := record.underlying_category;
    
    if record.nr_arguments_of_congruence_func = 1 then
      
      record.nr_arguments_of_congruence_func := 2;
      
      congruence_func := record.congruence_func;
      
      record.congruence_func := { alpha, beta } -> congruence_func( SubtractionForMorphisms( ambient_cat, alpha, beta ) );
      
      return QuotientCategory( record : FinalizeCategory := CAP_NAMED_ARGUMENTS.FinalizeCategory, overhead := CAP_NAMED_ARGUMENTS.overhead );
      
    fi;
     
    if IsBound( record.name ) then
      name := record.name;
    else
      name := Concatenation( "QuotientCategory( ", Name( ambient_cat ), " )" );
    fi;
    
    if IsBound( record.category_filter ) then
      category_filter := record.category_filter;
    else
      category_filter := IsQuotientCategory;
    fi;
    
    if IsBound( record.category_object_filter ) then
      category_object_filter := record.category_object_filter;
    else
      category_object_filter := IsQuotientCategoryObject;
    fi;
   
    if IsBound( record.category_morphism_filter ) then
      category_morphism_filter := record.category_morphism_filter;
    else
      category_morphism_filter := IsQuotientCategoryMorphism;
    fi;
    
    object_constructor := { quotient_cat, datum } -> CreateCapCategoryObjectWithAttributes( quotient_cat, UnderlyingCell, datum );
    
    object_datum := { quotient_cat, o } -> UnderlyingCell( o );
    
    morphism_constructor := { quotient_cat, S, datum, R } -> CreateCapCategoryMorphismWithAttributes( quotient_cat, S, R, UnderlyingCell, datum );
    
    morphism_datum := { quotient_cat, m } -> UnderlyingCell( m );
    
    list_of_operations_to_install := Intersection( ListPrimitivelyInstalledOperationsOfCategory( ambient_cat ), CAP_INTERNAL_METHOD_NAME_LIST_FOR_QUOTIENT_CATEGORY );
    
    if HasCommutativeSemiringOfLinearCategory( ambient_cat ) then
        commutative_semiring := CommutativeSemiringOfLinearCategory( ambient_cat );
    else
        commutative_semiring := fail;
    fi;
    
    properties := [ "IsObjectFiniteCategory",
                    "IsFinitelyPresentedCategory",
                    "IsFiniteCategory",
                    "IsCocartesianCategory",
                    "IsCartesianCategory",
                    "IsAbCategory",
                    "IsLinearCategoryOverCommutativeRing",
                    "IsAdditiveCategory",
                    ];
    
    if HasIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( ambient_cat ) and
         IsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( ambient_cat ) and
         HasCommutativeSemiringOfLinearCategory( ambient_cat ) then
        
        if HasIsFieldForHomalg( commutative_semiring ) and IsFieldForHomalg( commutative_semiring ) then
            Add( properties, "IsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms" );
        fi;
        
    fi;
    
    properties := Intersection( ListKnownCategoricalProperties( ambient_cat ), properties );
    
    if IsBound( record.extra_properties ) then
        properties := SortedList( Concatenation( properties, record.extra_properties ) );
    fi;
    
    create_func_bool :=
          function ( name, quotient_cat )
            return Pair( """
                    function( input_arguments... )
                      
                      return CallFuncList( operation_name, List( NTuple( number_of_arguments, input_arguments... ){ [ 2 .. number_of_arguments ] }, UnderlyingCell ) );
                      
                    end
                    """, OperationWeight( ambient_cat, name ) );
          end;
    
    create_func_object :=
          function ( name, quotient_cat )
            
            if name in [ "TerminalObject", "InitialObject", "ZeroObject" ] then
              return Pair( """
                      function( input_arguments... )
                        
                        return ObjectConstructor( cat, operation_name( AmbientCategory( cat ) ) );
                        
                      end
                      """, OperationWeight( ambient_cat, name ) );
            
            elif name in [ "DirectProduct", "Coproduct", "DirectSum" ] then
              
              ## a constructor for universal objects: DirectSum
              return Pair( """
                      function ( input_arguments... )
                        local i_arg;
                        
                        i_arg := NTuple( number_of_arguments, input_arguments... );
                        
                        return ObjectConstructor( cat, operation_name( AmbientCategory( cat ), List( i_arg[2], UnderlyingCell ) ) );
                        
                      end
                      """, OperationWeight( ambient_cat, name ) );
            
            else
              
              Print( "WARNING: the category constructor 'QuotientCategory' cannot deal with ", name, " yet\n" );
              return "ReturnFail";
            
            fi;
          
          end;
    
    create_func_morphism :=
      function ( name, cat )
        local info;
        
        info := CAP_INTERNAL_METHOD_NAME_RECORD.(name);
        
        return Pair( ReplacedStringViaRecord(
                """
                function ( input_arguments... )
                  local underlying_cat, i_arg;
                  
                  underlying_cat := AmbientCategory( cat );
                  
                  i_arg := NTuple( number_of_arguments, input_arguments... );
                  
                  return MorphismConstructor( cat, top_source, operation_name( sequence_of_arguments... ), top_range );
        
        end
        """,
        rec( sequence_of_arguments := Concatenation( [ "underlying_cat" ],
             List( [ 2 .. Length( info.filter_list ) ],
                   function( j )
                     local type;
                     
                     type := info.filter_list[j];
                     
                     if type = "integer" then
                         return Concatenation( "i_arg[", String( j ), "]" );
                     elif type in [ "object", "morphism" ] then
                         return Concatenation( "UnderlyingCell( i_arg[", String( j ), "] )" );
                     elif type in [ "list_of_objects", "list_of_morphisms" ] then
                         return Concatenation( "List( i_arg[", String( j ), "], UnderlyingCell )" );
                     elif type = "list_of_lists_of_morphisms" then
                         return Concatenation( "List( i_arg[", String( j ), "], x -> List( x, y -> UnderlyingCell( y ) ) )" );
                     else
                         Error( "can only deal with \"integer\", \"object\", \"morphism\", \"list_of_objects\", \"list_of_morphisms\"" );
                     fi;
                     
                  end ) ) ) ), OperationWeight( ambient_cat, name ) );
    
    end;
    
    if IsBound( ambient_cat!.supports_empty_limits ) then
        supports_empty_limits := ambient_cat!.supports_empty_limits;
    else
        supports_empty_limits := false;
    fi;
    
    quotient_cat :=
      CategoryConstructor(
        rec( name := name,
                   category_filter := category_filter,
                   category_object_filter := category_object_filter,
                   category_morphism_filter := category_morphism_filter,
                   #commutative_semiring_of_linear_category := commutative_semiring,
                   properties := properties,
                   object_constructor := object_constructor,
                   object_datum := object_datum,
                   morphism_constructor := morphism_constructor,
                   morphism_datum := morphism_datum,
                   underlying_category_getter_string := "AmbientCategory",
                   underlying_category := ambient_cat,
                   list_of_operations_to_install := list_of_operations_to_install,
                   supports_empty_limits := supports_empty_limits,
                   create_func_bool := create_func_bool,
                   create_func_object := create_func_object,
                   create_func_morphism := create_func_morphism ) : overhead := CAP_NAMED_ARGUMENTS.overhead );
    
    SetAmbientCategory( quotient_cat, ambient_cat );
    
    if CanCompute( ambient_cat, "SetOfObjectsOfCategory" ) then
        
        ##
        AddSetOfObjectsOfCategory( quotient_cat,
          function( quotient_cat )
            local ambient_cat, objects;
            
            ambient_cat := AmbientCategory( quotient_cat );
            
            objects := SetOfObjects( ambient_cat );
            
            return List( objects, o -> ObjectConstructor( quotient_cat, o ) );
            
        end, OperationWeight( ambient_cat, "SetOfObjectsOfCategory" ) );
        
    fi;
    
    SetQuotientCategoryCongruenceFunction( quotient_cat, record.congruence_func );
    
    if commutative_semiring <> fail then
        SetCommutativeSemiringOfLinearCategory( quotient_cat, commutative_semiring );
    fi;
    
    AddIsCongruentForMorphisms( quotient_cat,
      function( quotient_cat, phi, psi )
      
        return QuotientCategoryCongruenceFunction( quotient_cat )( UnderlyingCell( phi ), UnderlyingCell( psi ) );
        
    end );
    
    if CanCompute( ambient_cat, "MultiplyWithElementOfCommutativeSemiringForMorphisms" ) then
        
        ##
        AddMultiplyWithElementOfCommutativeSemiringForMorphisms( quotient_cat,
          function( quotient_cat, r, phi )
            
            return MorphismConstructor( quotient_cat, Source( phi ), MultiplyWithElementOfCommutativeSemiringForMorphisms( AmbientCategory( quotient_cat ), r, UnderlyingCell( phi ) ), Target( phi ) );
            
        end, OperationWeight( ambient_cat, "MultiplyWithElementOfCommutativeSemiringForMorphisms" ) );
    
    fi;
    
    ADD_FUNCTIONS_OF_RANDOM_METHODS_TO_QUOTIENT_CATEGORY( quotient_cat );
    
    if CAP_NAMED_ARGUMENTS.FinalizeCategory then
      
      Finalize( quotient_cat );
      
    fi;
    
    return quotient_cat;
    
end ) );


InstallGlobalFunction( ADD_FUNCTIONS_OF_RANDOM_METHODS_TO_QUOTIENT_CATEGORY,
  function( quotient_cat )
    local ambient_cat;
    
    ambient_cat := AmbientCategory( quotient_cat );
    
    if CanCompute( ambient_cat, "RandomObjectByInteger" ) then
        
        AddRandomObjectByInteger( quotient_cat,
            function( quotient_cat, i )
              return ObjectConstructor( quotient_cat, RandomObjectByInteger( AmbientCategory( quotient_cat ), i ) );
        end, OperationWeight( ambient_cat, "RandomObjectByInteger" ) );
        
    fi;
    
    if CanCompute( ambient_cat, "RandomMorphismWithFixedSourceAndRangeByInteger" ) then
        
        AddRandomMorphismWithFixedSourceAndRangeByInteger( quotient_cat,
            function( quotient_cat, S, R, i )
                local alpha;
                alpha := RandomMorphismWithFixedSourceAndRangeByInteger( AmbientCategory( quotient_cat ), UnderlyingCell( S ), UnderlyingCell( R ), i );
                return MorphismConstructor( quotient_cat,  ObjectConstructor( quotient_cat, Source( alpha ) ), alpha, ObjectConstructor( quotient_cat, Target( alpha ) ) );
        end, OperationWeight( ambient_cat, "RandomMorphismWithFixedSourceAndRangeByInteger" ) );
        
    fi;
    
    if CanCompute( ambient_cat, "RandomMorphismWithFixedSourceByInteger" ) then
        
        AddRandomMorphismWithFixedSourceByInteger( quotient_cat,
            function( quotient_cat, S, i )
                local alpha;
                alpha := RandomMorphismWithFixedSourceByInteger( AmbientCategory( quotient_cat ), UnderlyingCell( S ), i );
                return MorphismConstructor( quotient_cat,  S, alpha, ObjectConstructor( quotient_cat, Target( alpha ) ) );
        end, OperationWeight( ambient_cat, "RandomMorphismWithFixedSourceByInteger" ) );
        
    fi;
    
    if CanCompute( ambient_cat, "RandomMorphismWithFixedRangeByInteger" ) then
        
        AddRandomMorphismWithFixedRangeByInteger( quotient_cat,
            function( quotient_cat, R, i )
                local alpha;
                alpha := RandomMorphismWithFixedRangeByInteger( AmbientCategory( quotient_cat ), UnderlyingCell( R ), i );
                return MorphismConstructor( quotient_cat,  ObjectConstructor( quotient_cat, Source( alpha ) ), alpha, R );
        end, OperationWeight( ambient_cat, "RandomMorphismWithFixedRangeByInteger" ) );
        
    fi;
    
    if CanCompute( ambient_cat, "RandomMorphismByInteger" ) then
        
        AddRandomMorphismByInteger( quotient_cat,
            function( quotient_cat, i )
                local alpha;
                alpha := RandomMorphismByInteger( AmbientCategory( quotient_cat ), i );
                return MorphismConstructor( quotient_cat,  ObjectConstructor( quotient_cat, Source( alpha ) ), alpha, ObjectConstructor( quotient_cat, Target( alpha ) ) );
        end, OperationWeight( ambient_cat, "RandomMorphismByInteger" ) );
    fi;
    
    if CanCompute( ambient_cat, "RandomObjectByList" ) then
        
        AddRandomObjectByList( quotient_cat,
            function( quotient_cat, L )
              return ObjectConstructor( quotient_cat, RandomObjectByList( AmbientCategory( quotient_cat ), L ) );
        end, OperationWeight( ambient_cat, "RandomObjectByList" ) );
        
    fi;
    
    if CanCompute( ambient_cat, "RandomMorphismWithFixedSourceAndRangeByList" ) then
        
        AddRandomMorphismWithFixedSourceAndRangeByList( quotient_cat,
            function( quotient_cat, S, R, L )
                local alpha;
                alpha := RandomMorphismWithFixedSourceAndRangeByList( AmbientCategory( quotient_cat ), UnderlyingCell( S ), UnderlyingCell( R ), L );
                return MorphismConstructor( quotient_cat,  ObjectConstructor( quotient_cat, Source( alpha ) ), alpha, ObjectConstructor( quotient_cat, Target( alpha ) ) );
        end, OperationWeight( ambient_cat, "RandomMorphismWithFixedSourceAndRangeByList" ) );
        
    fi;
    
    if CanCompute( ambient_cat, "RandomMorphismWithFixedSourceByList" ) then
        
        AddRandomMorphismWithFixedSourceByList( quotient_cat,
            function( quotient_cat, S, L )
                local alpha;
                alpha := RandomMorphismWithFixedSourceByList( AmbientCategory( quotient_cat ), UnderlyingCell( S ), L );
                return MorphismConstructor( quotient_cat,  S, alpha, ObjectConstructor( quotient_cat, Target( alpha ) ) );
        end, OperationWeight( ambient_cat, "RandomMorphismWithFixedSourceByList" ) );
        
    fi;
    
    if CanCompute( ambient_cat, "RandomMorphismWithFixedRangeByList" ) then
        
        AddRandomMorphismWithFixedRangeByList( quotient_cat,
            function( quotient_cat, R, L )
                local alpha;
                alpha := RandomMorphismWithFixedRangeByList( AmbientCategory( quotient_cat ), UnderlyingCell( R ), L );
                return MorphismConstructor( quotient_cat,  ObjectConstructor( quotient_cat, Source( alpha ) ), alpha, R );
        end, OperationWeight( ambient_cat, "RandomMorphismWithFixedRangeByList" ) );
        
    fi;
    
    if CanCompute( ambient_cat, "RandomMorphismByList" ) then
        
        AddRandomMorphismByList( quotient_cat,
            function( quotient_cat, L )
                local alpha;
                alpha := RandomMorphismByList( AmbientCategory( quotient_cat ), L );
                return MorphismConstructor( quotient_cat,  ObjectConstructor( quotient_cat, Source( alpha ) ), alpha, ObjectConstructor( quotient_cat, Target( alpha ) ) );
        end, OperationWeight( ambient_cat, "RandomMorphismByList" ) );
        
    fi;
    
end );

##
InstallMethodForCompilerForCAP( SetOfObjects,
        "for a quotient category",
        [ IsQuotientCategory ],
        
  function( quotient_cat )
    
    return SetOfObjectsOfCategory( quotient_cat );
    
end );

##
InstallMethodForCompilerForCAP( SetOfGeneratingMorphisms,
        "for a quotient category",
        [ IsQuotientCategory ],
        
  function( quotient_cat )
    
    return SetOfGeneratingMorphismsOfCategory( quotient_cat );
    
end );

##
InstallOtherMethod( \/,
            [ IsCapCategoryObject, IsQuotientCategory ],
  
  function( o, quotient_cat )
    
    return ObjectConstructor( quotient_cat, o );
    
end );

##
InstallOtherMethod( \/,
            [ IsCapCategoryMorphism, IsQuotientCategory ],
            
  function( alpha, quotient_cat )
    
    return MorphismConstructor( quotient_cat,
                ObjectConstructor( quotient_cat, Source( alpha ) ),
                alpha,
                ObjectConstructor( quotient_cat, Target( alpha ) ) );
    
end );

##
InstallOtherMethod( \/,
            [ IsString, IsQuotientCategory ],
  
  function( name, quotient_cat )
    local ambient_cat, cell;
    
    ambient_cat := AmbientCategory( quotient_cat );
    
    cell := name / ambient_cat;
    
    if IsCapCategoryObject( cell ) or IsCapCategoryMorphism( cell ) then
        return cell / quotient_cat;
    else
        Error( "The name does not correspond to an object or morphism in the ambient category." );
    fi;
    
end );

#= comment for Julia
INSTALL_DOT_METHOD( IsQuotientCategory );
# =#

##
InstallMethodForCompilerForCAP( ExtendFunctorToQuotientCategoryData,
        "for a quotient category, a pair of functions, and a category",
        [ IsQuotientCategory, IsList, IsCapCategory ],
        
  function( QC, pair_of_funcs, category )
    local functor_on_objects, functor_on_morphisms,
          extended_functor_on_objects, extended_functor_on_morphisms;
    
    functor_on_objects := pair_of_funcs[1];
    functor_on_morphisms := pair_of_funcs[2];
    
    ## the code below is the doctrine-specific ur-algorithm for categories
    
    extended_functor_on_objects :=
      function( objQC )
        local objC;
        
        objC := ObjectDatum( QC, objQC );
        
        return functor_on_objects( objC );
        
    end;
    
    extended_functor_on_morphisms :=
      function( source, morQC, target )
        local morC;
        
        morC := MorphismDatum( QC, morQC );
        
        return functor_on_morphisms( source, morC, target );
        
    end;
    
    return Triple( QC,
                   Pair( extended_functor_on_objects, extended_functor_on_morphisms ),
                   category );
    
end );

##################################
##
## View & Display
##
##################################

##
InstallMethod( DisplayString,
        [ IsQuotientCategoryObject ],
        
  function ( a )
    
    return Concatenation( DisplayString( ObjectDatum( a ) ), "\nAn object in ", Name( CapCategory( a ) ), " given by the above data\n" );
    
end );

##
InstallMethod( DisplayString,
        [ IsQuotientCategoryMorphism ],
        
  function ( phi )
    
    return Concatenation( DisplayString( MorphismDatum( phi ) ), "\nA morphism in ", Name( CapCategory( phi ) ), " given by the above data\n" );
    
end );

##
InstallOtherMethod( LaTeXOutput,
            [ IsQuotientCategoryObject ],
  
  o -> LaTeXOutput( UnderlyingCell( o ) )
);

##
InstallOtherMethod( LaTeXOutput,
            [ IsQuotientCategoryMorphism ],
  
  alpha -> LaTeXOutput( UnderlyingCell( alpha ) )
);
