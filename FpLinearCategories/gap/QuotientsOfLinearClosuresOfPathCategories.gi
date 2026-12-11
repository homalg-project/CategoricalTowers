# SPDX-License-Identifier: GPL-2.0-or-later
# FpLinearCategories: Finitely presented linear categories by generating quivers and relations
#
# Implementations
#

##
BindGlobal( "QUOTIENT_CATEGORY_OF_LINEAR_CLOSURE_OF_PATH_CATEGORY",
  FunctionWithNamedArguments(
  [
    [ "range_of_HomStructure", fail ],
  ],
  function ( CAP_NAMED_ARGUMENTS, kC, relations )
    local C, q, name,
          reduced_gb, leading_monomials, congruence_func,
          category_filter, category_object_filter, category_morphism_filter,
          quo_kC, homQ, range_HomStructure, k;
    
    C := UnderlyingCategory( kC );
    
    if not IsPathCategory( C ) then
        Error( "the first argument must be a linear closure of path category\n" );
    fi;
    
    q := UnderlyingQuiver( C );
    
    ##
    name := List( relations{ [ 1 .. Minimum( 3, Length( relations ) ) ] }, rel -> CAP_INTERNAL_EXTRACT_STRING_OF_PATH( q, rel ) );
    
    if Length( relations ) > 3 then
        Add( name, "..." );
    fi;
    
    name := Concatenation( Name( kC ), " / [ ", JoinStringsWithSeparator( name, ", " ), " ]" );
    
    ##
    reduced_gb := ReducedGroebnerBasis( kC, relations );
    
    congruence_func := m -> IsZeroForMorphisms( kC, ReductionOfMorphism( kC, m, reduced_gb ) );
    
    category_filter := IsQuotientCategoryOfLinearClosureOfPathCategory;
    category_object_filter := IsObjectInQuotientCategoryOfLinearClosureOfPathCategory;
    category_morphism_filter := IsMorphismInQuotientCategoryOfLinearClosureOfPathCategory;
    
    ##
    quo_kC :=
      QuotientCategory(
              rec( name := name,
                   nr_arguments_of_congruence_func := 1,
                   congruence_func := congruence_func,
                   underlying_category := kC,
                   category_filter := category_filter,
                   category_object_filter := category_object_filter,
                   category_morphism_filter := category_morphism_filter )
              : FinalizeCategory := false );
    
    SetUnderlyingQuiver( quo_kC, UnderlyingQuiver( C ) );
    SetDefiningRelations( quo_kC, relations );
    SetGroebnerBasisOfDefiningRelations( quo_kC, reduced_gb );
    
    AddSetOfGeneratingMorphismsOfCategory( quo_kC,
      function( quo_kC )
        local kC;
        
        kC := AmbientCategory( quo_kC );
        
        return List( SetOfGeneratingMorphisms( kC ), m ->
                     MorphismConstructor( quo_kC,
                             SetOfObjects( quo_kC )[ObjectIndex( ObjectDatum( kC, Source( m ) ) )],
                             m,
                             SetOfObjects( quo_kC )[ObjectIndex( ObjectDatum( kC, Target( m ) ) )] ) );
        
    end );
    
    ##
    AddDecompositionOfMorphismInFinitelyGeneratedLinearCategory( quo_kC,
      function( quo_kC, mor )
        local kC, representative;
        
        kC := AmbientCategory( quo_kC );
        
        ## decompose the canonical representative which is computed via ReductionOfMorphism( kC, MorphismDatum( quo_kC, mor ), GroebnerBasisOfDefiningRelations( quo_kC ) );
        ## in particular, the morphisms which are zero in the quotient category yield the empty linear combination
        ## Decomposing the datum of <mor> would also yield a valid decomposition but we learn nothing new from it.
        representative := CanonicalRepresentative( mor );
        
        ## the i-th generating morphism of quo_kC is the class of the i-th generating morphism of kC
        return DecompositionOfMorphismInFinitelyGeneratedLinearCategory( kC, representative );
        
    end );
    
    ## the defining linear relations of kC together with the defining relations of quo_kC,
    ## the latter are morphisms in kC and are decomposed there
    AddSetOfDefiningLinearRelationsOfLinearCategory( quo_kC,
      function( quo_kC )
        local kC;
        
        kC := AmbientCategory( quo_kC );
        
        return Concatenation(
                       SetOfDefiningLinearRelationsOfLinearCategory( kC ),
                       List( DefiningRelations( quo_kC ),
                             function( relation )
                               local linear_combination;
                               
                               linear_combination := DecompositionOfMorphismInFinitelyGeneratedLinearCategory( kC, relation );
                               
                               return NTuple( 4,
                                              -1 + Int( ObjectIndex( ObjectDatum( kC, Source( relation ) ) ) ),
                                              -1 + Int( ObjectIndex( ObjectDatum( kC, Target( relation ) ) ) ),
                                              linear_combination[1],
                                              linear_combination[2] );
                               
                             end ) );
        
    end );
    
    # Hom-Structure
    
    leading_monomials := List( reduced_gb, g -> SupportMorphisms( g )[1] );
    
    if HasFiniteNumberOfMacaulayMorphisms( C, leading_monomials ) then
        
        homQ := MacaulayMorphisms( C, leading_monomials );
        
        SetExternalHoms( quo_kC,
                LazyHList( [ 1 .. NumberOfObjects( q ) ],
                        s -> LazyHList( [ 1 .. NumberOfObjects( q ) ],
                                t -> List( homQ[s][t],
                                        m -> CallFuncListAtRuntime( MorphismConstructor,
                                                [ quo_kC,
                                                  CallFuncListAtRuntime( SetOfObjects, [ quo_kC ] )[s],
                                                  MorphismConstructor( kC,
                                                          SetOfObjects( kC )[s],
                                                          Pair( [ One( UnderlyingRing( kC ) ) ], [ m ] ),
                                                          SetOfObjects( kC )[t] ),
                                                  CallFuncListAtRuntime( SetOfObjects, [ quo_kC ] )[t] ] ) ) ) ) );
        
        range_HomStructure := CAP_NAMED_ARGUMENTS.range_of_HomStructure;
        
        if range_HomStructure = fail then
            
            if HasRangeCategoryOfHomomorphismStructure( kC ) then
                
                range_HomStructure := RangeCategoryOfHomomorphismStructure( kC );
                
            else
                
                range_HomStructure := CategoryOfRows( UnderlyingRing( kC ) );
                
            fi;
            
        fi;
        
        SET_RANGE_CATEGORY_Of_HOMOMORPHISM_STRUCTURE( quo_kC, range_HomStructure );
        
        k := CommutativeSemiringOfLinearCategory( kC );
        
        if ( HasIsFieldForHomalg( k ) and IsFieldForHomalg( k ) ) or
           ForAll( relations, rel -> ForAll( CoefficientsList( rel ), coef -> IsUnit( k, coef ) ) ) then
            
            SetIsLinearCategoryOverCommutativeRingWithFinitelyGeneratedFreeExternalHoms( quo_kC, true );
            
        fi;
        
        ##
        AddBasisOfExternalHom( quo_kC,
          function ( quo_kC, source, target )
            local kC, s, t;
            
            kC := AmbientCategory( quo_kC );
            
            s := ObjectIndex( ObjectDatum( kC, ObjectDatum( quo_kC, source ) ) );
            t := ObjectIndex( ObjectDatum( kC, ObjectDatum( quo_kC, target ) ) );
            
            return ExternalHoms( quo_kC )[s][t];
            
        end );
        
        ##
        AddCoefficientsOfMorphism( quo_kC,
          function ( quo_kC, mor )
            local kC, s, t, support_mor, coeffs;
            
            kC := AmbientCategory( quo_kC );
            
            s := ObjectIndex( ObjectDatum( kC, ObjectDatum( quo_kC, Source( mor ) ) ) );
            t := ObjectIndex( ObjectDatum( kC, ObjectDatum( quo_kC, Target( mor ) ) ) );
            
            mor := ReductionOfMorphism( kC, MorphismDatum( quo_kC, mor ), GroebnerBasisOfDefiningRelations( quo_kC ) );
            
            support_mor := SupportMorphisms( mor );
            
            coeffs :=
              function ( m )
                local p;
                
                p := Position( support_mor, SupportMorphisms( MorphismDatum( quo_kC, m ) )[1] );
                
                if p = fail then
                    return Zero( UnderlyingRing( kC ) );
                else
                    return CoefficientsList( mor )[p];
                fi;
                
            end;
            
            return List( ExternalHoms( quo_kC )[s][t], coeffs );
            
        end );
        
    fi;
    
    INSTALL_CANONICAL_REPRESENTATIVE_METHODS_IN_QUOTIENT_CATEGORIES_OF_LINEAR_CLOSURES_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS( quo_kC );
    INSTALL_VIEW_AND_DISPLAY_METHODS_IN_QUOTIENT_CATEGORIES_OF_LINEAR_CLOSURES_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS( quo_kC );
    
    Finalize( quo_kC );
    
    return quo_kC;
    
end ) );

##
BindGlobal( "QUOTIENT_CATEGORY_OF_LINEAR_CLOSURE_OF_QUOTIENT_OF_PATH_CATEGORY",
  
  function ( k_quo_C, relations )
    local quo_C, k, C, q, str_func,
          name, category_filter, category_object_filter, category_morphism_filter,
          object_constructor, object_datum, morphism_constructor, morphism_datum,
          kC, overhead, rel_1, rel_2, quo_kC,
          modeling_tower_object_constructor, modeling_tower_object_datum, modeling_tower_morphism_constructor, modeling_tower_morphism_datum,
          quo_k_quo_C;
    
    quo_C := UnderlyingCategory( k_quo_C );
    
    if not IsQuotientOfPathCategory( quo_C ) then
        Error( "the passed category must be a linear closure of a quotient category of a path category\n" );
    fi;
    
    k := UnderlyingRing( k_quo_C );
    
    C := AmbientCategory( quo_C );
    
    q := UnderlyingQuiver( C );
    
    str_func :=
      function ( rel )
        local str;
        
        str := ViewString( rel );
        
        return str{ [ 1 .. PositionSublist( str, ":" ) - Length( q!.colors.other ) - 1 ] };
        
    end;
    
    ##
    name := List( relations{ [ 1 .. Minimum( 3, Length( relations ) ) ] }, str_func );
    
    if Length( relations ) > 3 then
        Add( name, "..." );
    fi;
    
    name := Concatenation( Name( k_quo_C ), " / [ ", JoinStringsWithSeparator( name, ", " ), " ]" );
    
    ##
    category_filter := IsQuotientCategoryOfLinearClosureOfQuotientOfPathCategory;
    category_object_filter := IsObjectInQuotientCategoryOfLinearClosureOfQuotientOfPathCategory;
    category_morphism_filter := IsMorphismInQuotientCategoryOfLinearClosureOfQuotientOfPathCategory;
    
    ##
    object_constructor :=
      function ( quo_k_quo_C, obj )
        
        return CreateCapCategoryObjectWithAttributes( quo_k_quo_C,
                       UnderlyingCell, obj );
        
    end;
    
    object_datum := { quo_k_quo_C, obj } -> UnderlyingCell( obj );
    
    ##
    morphism_constructor :=
      function ( quo_k_quo_C, S, mor, T )
        
        return CreateCapCategoryMorphismWithAttributes( quo_k_quo_C,
                       S,
                       T,
                       UnderlyingCell, mor );

    end;
    
    morphism_datum := { quo_k_quo_C, mor } -> UnderlyingCell( mor );
    
    ## building the categorical tower:
    
    kC := LinearClosure( k, C
                  #= comment for Julia
                  : overhead := false
                  # =#
                  );
    
    rel_1 := List( GroebnerBasisOfDefiningRelations( quo_C ), m ->
                   CallFuncListAtRuntime(
                           MorphismConstructor,
                           [ kC,
                             CallFuncListAtRuntime( SetOfObjects, [ kC ] )[ObjectIndex( Source( m[1] ) )],
                             Pair( [ One( k ), MinusOne( k ) ], m ),
                             CallFuncListAtRuntime( SetOfObjects, [ kC ] )[ObjectIndex( Target( m[1] ) )] ] ) );
    
    rel_2 := List( relations, m ->
                   CallFuncListAtRuntime(
                           MorphismConstructor,
                           [ kC,
                             CallFuncListAtRuntime( SetOfObjects, [ kC ] )[ObjectIndex( ObjectDatum( quo_C, ObjectDatum( k_quo_C, Source( m ) ) ) )],
                             Pair( CoefficientsList( m ), List( SupportMorphisms( m ), CanonicalRepresentative ) ),
                             CallFuncListAtRuntime( SetOfObjects, [ kC ] )[ObjectIndex( ObjectDatum( quo_C, ObjectDatum( k_quo_C, Target( m ) ) ) )] ] ) );
    
    quo_kC := CallFuncListAtRuntime( QUOTIENT_CATEGORY_OF_LINEAR_CLOSURE_OF_PATH_CATEGORY,  [ kC, Concatenation( rel_1, rel_2 ) ] );
    
    ## from the raw object data to the object in the highest stage of the tower
    modeling_tower_object_constructor :=
      function ( quo_k_quo_C, obj_datum )
        local k_quo_C, quo_C, quo_kC;
        
        k_quo_C := AmbientCategory( quo_k_quo_C );
        
        quo_C := UnderlyingCategory( k_quo_C );
        
        quo_kC := ModelingCategory( quo_k_quo_C );
        
        return SetOfObjects( quo_kC )[ObjectIndex( ObjectDatum( quo_C, ObjectDatum( k_quo_C, obj_datum ) ) )];
        
    end;
    
    ## from the object in the highest stage of the tower to the raw object datum
    modeling_tower_object_datum :=
      function ( quo_k_quo_C, obj )
        local k_quo_C, quo_kC, kC;
        
        k_quo_C := AmbientCategory( quo_k_quo_C );
        
        quo_kC := ModelingCategory( quo_k_quo_C );
        
        kC := AmbientCategory( quo_kC );
        
        return SetOfObjects( k_quo_C )[ObjectIndex( ObjectDatum( kC, ObjectDatum( quo_kC, obj ) ) )];
        
    end;
    
    ## from the raw morphism datum to the morphism in the highest stage of the tower
    modeling_tower_morphism_constructor :=
      function ( quo_k_quo_C, source, mor_datum, target )
        local quo_kC, kC, coeffs, suppor;
        
        quo_kC := ModelingCategory( quo_k_quo_C );
        
        kC := AmbientCategory( quo_kC );
        
        coeffs := CoefficientsList( mor_datum );
        suppor := List( SupportMorphisms( mor_datum ), CanonicalRepresentative );
        
        return MorphismConstructor( quo_kC,
                       source,
                       MorphismConstructor( kC, ObjectDatum( quo_kC, source ), Pair( coeffs, suppor ), ObjectDatum( quo_kC, target ) ),
                       target );
        
    end;
    
    ## from the morphism in the highest stage of the tower to the raw morphism datum
    modeling_tower_morphism_datum :=
      function ( quo_k_quo_C, mor )
        local quo_kC, kC, k_quo_C, quo_C, s, t, coeffs, suppor;
        
        quo_kC := ModelingCategory( quo_k_quo_C );
        
        kC := AmbientCategory( quo_kC );
        
        k_quo_C := AmbientCategory( quo_k_quo_C );
        
        quo_C := UnderlyingCategory( k_quo_C );
        
        s := ObjectIndex( ObjectDatum( kC, ObjectDatum( quo_kC, Source( mor ) ) ) );
        t := ObjectIndex( ObjectDatum( kC, ObjectDatum( quo_kC, Target( mor ) ) ) );
        
        coeffs := CoefficientsList( MorphismDatum( quo_kC, mor ) );
        
        suppor := List( SupportMorphisms( MorphismDatum( quo_kC, mor ) ), m ->
                        MorphismConstructor( quo_C,
                                SetOfObjects( quo_C )[s],
                                m,
                                SetOfObjects( quo_C )[t] ) );
        
        return MorphismConstructor( k_quo_C,
                       SetOfObjects( k_quo_C )[s],
                       Pair( coeffs, suppor ),
                       SetOfObjects( k_quo_C )[t] );
        
    end;
    
    ##
    quo_k_quo_C :=
      ReinterpretationOfCategory( quo_kC,
              rec( name := name,
                   category_filter := category_filter,
                   category_object_filter := category_object_filter,
                   category_morphism_filter := category_morphism_filter,
                   object_constructor := object_constructor,
                   object_datum := object_datum,
                   morphism_datum := morphism_datum,
                   morphism_constructor := morphism_constructor,
                   modeling_tower_object_constructor := modeling_tower_object_constructor,
                   modeling_tower_object_datum := modeling_tower_object_datum,
                   modeling_tower_morphism_constructor := modeling_tower_morphism_constructor,
                   modeling_tower_morphism_datum := modeling_tower_morphism_datum,
                   only_primitive_operations := true )
              : FinalizeCategory := false );
    
    quo_k_quo_C!.is_computable := true;
    
    SetUnderlyingQuiver( quo_k_quo_C, UnderlyingQuiver( C ) );
    SetAmbientCategory( quo_k_quo_C, k_quo_C );
    SetDefiningRelations( quo_k_quo_C, relations );
    
    AddSetOfObjectsOfCategory( quo_k_quo_C,
      function( quo_k_quo_C )
        local quo_kC;
        
        quo_kC := ModelingCategory( quo_k_quo_C );
        
        return List( SetOfObjects( quo_kC ), obj -> ReinterpretationOfObject( quo_k_quo_C, obj ) );
        
    end );
    
    AddSetOfGeneratingMorphismsOfCategory( quo_k_quo_C,
      function( quo_k_quo_C )
        local quo_kC, q;
        
        quo_kC := ModelingCategory( quo_k_quo_C );
        
        q := UnderlyingQuiver( quo_kC );
        
        return ListN( IndicesOfSources( q ), SetOfGeneratingMorphisms( quo_kC ), IndicesOfTargets( q ), { s, m, t } ->
                      ReinterpretationOfMorphism( quo_k_quo_C,
                              SetOfObjects( quo_k_quo_C )[s],
                              m,
                              SetOfObjects( quo_k_quo_C )[t] ) );
        
    end );
    
    ##
    AddDecompositionOfMorphismInFinitelyGeneratedLinearCategory( quo_k_quo_C,
      function( quo_k_quo_C, mor )
        local quo_kC;
        
        quo_kC := ModelingCategory( quo_k_quo_C );
        
        ## the i-th generating morphism of quo_k_quo_C is the reinterpretation of the i-th generating morphism of quo_kC
        return DecompositionOfMorphismInFinitelyGeneratedLinearCategory( quo_kC, ModelingMorphism( quo_k_quo_C, mor ) );
        
    end );
    
    ## the defining linear relations of k_quo_C together with the defining relations of quo_k_quo_C,
    ## the latter are morphisms in k_quo_C and are decomposed there
    AddSetOfDefiningLinearRelationsOfLinearCategory( quo_k_quo_C,
      function( quo_k_quo_C )
        local k_quo_C;
        
        k_quo_C := AmbientCategory( quo_k_quo_C );
        
        return Concatenation(
                       SetOfDefiningLinearRelationsOfLinearCategory( k_quo_C ),
                       List( DefiningRelations( quo_k_quo_C ),
                             function( relation )
                               local linear_combination;
                               
                               linear_combination := DecompositionOfMorphismInFinitelyGeneratedLinearCategory( k_quo_C, relation );
                               
                               return NTuple( 4,
                                              -1 + Int( ObjectIndex( ObjectDatum( k_quo_C, Source( relation ) ) ) ),
                                              -1 + Int( ObjectIndex( ObjectDatum( k_quo_C, Target( relation ) ) ) ),
                                              linear_combination[1],
                                              linear_combination[2] );
                               
                             end ) );
        
    end );
    
    if HasIsEquippedWithHomomorphismStructure( quo_kC ) and IsEquippedWithHomomorphismStructure( quo_kC ) then
        
        SetRangeCategoryOfHomomorphismStructure( quo_k_quo_C, RangeCategoryOfHomomorphismStructure( quo_kC ) );
        
    fi;
    
    INSTALL_CANONICAL_REPRESENTATIVE_METHODS_IN_QUOTIENT_CATEGORIES_OF_LINEAR_CLOSURES_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS( quo_k_quo_C );
    INSTALL_VIEW_AND_DISPLAY_METHODS_IN_QUOTIENT_CATEGORIES_OF_LINEAR_CLOSURES_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS( quo_k_quo_C );
    
    Finalize( quo_k_quo_C );
    
    return quo_k_quo_C;
    
end );

##
InstallOtherMethod( \/,
        [ IsLinearClosure, IsDenseList ],
  
  QuotientCategory );

InstallOtherMethod( QuotientCategory,
        [ IsLinearClosure, IsDenseList ],
        
  function( kC, relations )
    local C;

    C := UnderlyingCategory( kC );
    
    if IsPathCategory( C ) then
        
        return QUOTIENT_CATEGORY_OF_LINEAR_CLOSURE_OF_PATH_CATEGORY( kC, relations );
        
    elif IsQuotientOfPathCategory( C ) then
        
        return QUOTIENT_CATEGORY_OF_LINEAR_CLOSURE_OF_QUOTIENT_OF_PATH_CATEGORY( kC, relations );
        
    else
        
        TryNextMethod( );
        
    fi;
    
end );

##
InstallGlobalFunction( INSTALL_CANONICAL_REPRESENTATIVE_METHODS_IN_QUOTIENT_CATEGORIES_OF_LINEAR_CLOSURES_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS,
  
  function ( quo_cat )
    
    if IsPathCategory( UnderlyingCategory( AmbientCategory( quo_cat ) ) ) then
        
        ##
        InstallOtherMethod( CanonicalRepresentative,
                [ MorphismFilter( quo_cat ) ],
          
          function ( mor )
            local quo_kC, kC;
            
            quo_kC := CapCategory( mor );
            
            kC := AmbientCategory( quo_kC );
            
            return ReductionOfMorphism( kC, MorphismDatum( quo_kC, mor ), GroebnerBasisOfDefiningRelations( quo_kC ) );
            
        end );
        
    else
        
        ##
        InstallOtherMethod( CanonicalRepresentative,
                [ MorphismFilter( quo_cat ) ],
          
          function ( mor )
            local quo_k_quo_C, quo_kC, source, target;
            
            quo_k_quo_C := CapCategory( mor );
            
            quo_kC := ModelingCategory( quo_k_quo_C );
            
            source := ModelingObject( quo_k_quo_C, Source( mor ) );
            target := ModelingObject( quo_k_quo_C, Target( mor ) );
            
            return ModelingTowerMorphismDatum( quo_k_quo_C,
                      MorphismConstructor( quo_kC, source, CanonicalRepresentative( ModelingMorphism( quo_k_quo_C, mor ) ), target ) );
            
        end );
        
    fi;
    
end );

##
InstallGlobalFunction( INSTALL_VIEW_AND_DISPLAY_METHODS_IN_QUOTIENT_CATEGORIES_OF_LINEAR_CLOSURES_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS,
  
  function ( quo_cat )
    local q, C;
    
    C := UnderlyingCategory( AmbientCategory( quo_cat ) );
    
    if IsQuotientOfPathCategory( C ) then
      
      C := AmbientCategory( C );
      
    fi;
    
    q := UnderlyingQuiver( C );
    
    ##
    InstallMethod( DisplayString,
              [ ObjectFilter( quo_cat ) ],
    
     o -> Concatenation( ViewString( o ), "\n" ) );
    
    ##
    InstallMethod( ViewString,
              [ ObjectFilter( quo_cat ) ],
      
      function ( obj )
        
        return ViewString( ObjectDatum( obj ) );
        
    end );
    
    ##
    InstallMethod( DisplayString,
              [ MorphismFilter( quo_cat ) ],
    
    m -> Concatenation( ViewString( m ), "\n" ) );
    
    ##
    InstallMethod( ViewString,
              [ MorphismFilter( quo_cat ) ],
      function ( mor )
        local colors, string;
        
        colors := q!.colors;
        
        string := ViewString( CanonicalRepresentative( mor ) );
        string := Concatenation( "[", string );
        return ReplacedString(
                  string,
                  Concatenation( colors!.other, ":" ),
                  Concatenation( colors.reset, "]", colors.other, ":") );
        
    end );
    
end );

##
InstallMethod( IsAdmissibleAlgebroid,
        [ IsQuotientCategoryOfLinearClosureOfQuotientOfPathCategory ],
        
  function( quo_cat )
    local quo_cat_op, is_admissible;
    
    if HasOppositeOfObjectFiniteCategory( quo_cat ) then
        
        quo_cat_op := OppositeOfObjectFiniteCategory( quo_cat );
        
        if HasIsAdmissibleAlgebroid( quo_cat_op ) then
            return IsAdmissibleAlgebroid( quo_cat_op );
        fi;
        
    fi;
    
    is_admissible := IsAdmissibleAlgebroid( ModelingCategory( quo_cat ) );
    
    if HasOppositeOfObjectFiniteCategory( quo_cat ) then
        
        quo_cat_op := OppositeOfObjectFiniteCategory( quo_cat );
        
        SetIsAdmissibleAlgebroid( quo_cat_op, is_admissible );
        
    fi;
    
    return is_admissible;
    
end );

##
InstallMethod( IsAdmissibleAlgebroid,
        [ IsQuotientCategoryOfLinearClosureOfPathCategory ],
        
  function( quo_cat )
    local quo_cat_op, kC, ring, C, q, I, dim_func, current_dim, dim, power, is_admissible;
    
    if HasOppositeOfObjectFiniteCategory( quo_cat ) then
        
        quo_cat_op := OppositeOfObjectFiniteCategory( quo_cat );
        
        if HasIsAdmissibleAlgebroid( quo_cat_op ) then
            return IsAdmissibleAlgebroid( quo_cat_op );
        fi;
        
    fi;
    
    kC := AmbientCategory( quo_cat );
    
    ring := UnderlyingRing( kC );
    
    C := UnderlyingCategory( kC );
    
    q := UnderlyingQuiver( C );
    
    I := GroebnerBasisOfDefiningRelations( quo_cat );
    
    if IsEmpty( I ) then
        
        is_admissible := IsAdmissibleAlgebroid( kC );
        
    else
        
        dim_func :=
          function( power )
            local power_ideal, reduced_gb, leading_monomials, homQ;
            
            power_ideal :=
              Concatenation( List( [ 1 .. NumberOfObjects( q ) ], s ->
                Concatenation( List( [ 1 .. NumberOfObjects( q ) ], t ->
                  List( ExternalHomsWithGivenLength( C, power )[s][t], m ->
                    MorphismConstructor( kC, SetOfObjects( kC )[s], Pair( [ One( ring ) ], [ m ] ), SetOfObjects( kC )[t] ) ) ) ) ) );
            
            reduced_gb := ReducedGroebnerBasis( kC, Concatenation( I, power_ideal ) );
            
            leading_monomials := List( reduced_gb, g -> SupportMorphisms( g )[1] );
            
            homQ := MacaulayMorphisms( C, leading_monomials );
            
            return Sum( List( ListOfValues( homQ ), l -> Sum( List( ListOfValues( l ), Length ) ) ) );
            
          end;
        
        power := BigInt( 2 );
        
        current_dim := dim_func( power );
        
        # i.e., we can reduce an identity or an arrow using the PowerOfArrowIdeal(A, 2)
        if current_dim < NumberOfObjects( q ) + NumberOfMorphisms( q ) then
            return false;
        fi;
        
        while true do
          
          power := power + 1;
          dim := dim_func( power );
          
          if dim = current_dim then
              break;
          fi;
          
          current_dim := dim;
          
        od;
        
        is_admissible := current_dim = Dimension( quo_cat );
        
    fi;
    
    if HasOppositeOfObjectFiniteCategory( quo_cat ) then
        
        quo_cat_op := OppositeOfObjectFiniteCategory( quo_cat );
        
        SetIsAdmissibleAlgebroid( quo_cat_op, is_admissible );
        
    fi;
    
    return is_admissible;
    
end );
