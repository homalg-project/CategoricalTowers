# SPDX-License-Identifier: GPL-2.0-or-later
# FpLinearCategories: Finitely presented linear categories by generating quivers and relations
#
# Implementations
#

BindGlobal( "LINEAR_CLOSURE_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS",
  FunctionWithNamedArguments(
  [
    [ "admissible_order", fail ],
    [ "colors", fail ],
  ],
  function ( CAP_NAMED_ARGUMENTS, rows, C )
    local k, sorting_func, order, kC, category_filter, category_object_filter, category_morphism_filter;
    
    k := CommutativeSemiringOfLinearCategory( rows );
    
    if CAP_NAMED_ARGUMENTS.colors = fail then
        
        CAP_NAMED_ARGUMENTS.colors := rec( coeff := "", other := "", reset := "" );
        
    elif CAP_NAMED_ARGUMENTS.colors = true then
        
        CAP_NAMED_ARGUMENTS.colors := rec( coeff := "\033[35m", other := "\033[31m", reset := "\033[0m" );
        
    fi;
    
    if CAP_NAMED_ARGUMENTS.admissible_order = fail then
        
        if IsPathCategory( C ) then
            CAP_NAMED_ARGUMENTS.admissible_order := C!.admissible_order;
        elif IsQuotientCategory( C ) then
            CAP_NAMED_ARGUMENTS.admissible_order := AmbientCategory( C )!.admissible_order;
        else
            Error( "the category `C` is neither IsPathCategory nor IsQuotientCategory" );
        fi;
        
    else
        
        Assert( 0, CAP_NAMED_ARGUMENTS.admissible_order in [ "Dp", "dp" ] );
        
    fi;
    
    order := CAP_NAMED_ARGUMENTS.admissible_order;
    
    if IsPathCategory( C ) then
        
        category_filter := IsLinearClosureOfPathCategory;
        category_object_filter := IsObjectInLinearClosureOfPathCategory;
        category_morphism_filter := IsMorphismInLinearClosureOfPathCategory;
        
        # every morphism starts by its maximum monomial
        sorting_func := { mor_1, mor_2 } -> IsDescendingForMorphisms( C, mor_1, mor_2, order );
        
    else
        
        category_filter := IsLinearClosureOfQuotientOfPathCategory;
        category_object_filter := IsObjectInLinearClosureOfQuotientOfPathCategory;
        category_morphism_filter := IsMorphismInLinearClosureOfQuotientOfPathCategory;
        
        # every morphism starts by its maximum monomial
        sorting_func := { mor_1, mor_2 } -> IsDescendingForMorphisms( AmbientCategory( C ), CanonicalRepresentative( mor_1 ), CanonicalRepresentative( mor_2 ), order );
        
    fi;
    
    kC := LINEAR_CLOSURE_CONSTRUCTOR_USING_CategoryOfRows( rows, C, sorting_func :
            category_filter := category_filter,
            category_object_filter := category_object_filter,
            category_morphism_filter := category_morphism_filter,
            FinalizeCategory := false );
    
    SetIsObjectFiniteCategory( kC, true );
    
    kC!.admissible_order := order;
    
    kC!.colors := CAP_NAMED_ARGUMENTS.colors;
    
    kC!.Name := Concatenation( RingName( k ), "-", kC!.Name );
    
    SetUnderlyingQuiver( kC, UnderlyingQuiver( C ) );
    
    AddSetOfObjectsOfCategory( kC,
      function( kC )
        local C;
        
        C := UnderlyingCategory( kC );
        
        return List( SetOfObjects( C ), o -> ObjectConstructor( kC, o ) );
        
    end );
    
    AddSetOfGeneratingMorphismsOfCategory( kC,
      function( kC )
        local C;
        
        C := UnderlyingCategory( kC );
        
        return List( SetOfGeneratingMorphisms( C ), m ->
                     MorphismConstructor( kC,
                             SetOfObjects( kC )[ObjectIndex( Source( m ) )],
                             Pair( [ One( UnderlyingRing( kC ) ) ], [ m ] ),
                             SetOfObjects( kC )[ObjectIndex( Target( m ) )] ) );
        
    end );
    
    ##
    AddDecompositionOfMorphismInFinitelyGeneratedLinearCategory( kC,
      function( kC, alpha )
        local C;
        
        C := UnderlyingCategory( kC );
        
        ## the i-th generating morphism of kC is the image of the i-th generating morphism of C
        return Pair( CoefficientsList( alpha ),
                     List( SupportMorphisms( alpha ), m -> DecompositionOfMorphismInFinitelyGeneratedCategory( C, m ) ) );
        
    end );
    
    ## linearise the defining relations of C: the relation u = v becomes the linear relation u - v = 0
    AddSetOfDefiningLinearRelationsOfLinearCategory( kC,
      function( kC )
        local k;
        
        k := UnderlyingRing( kC );
        
        return List( SetOfDefiningRelationsOfCategory( UnderlyingCategory( kC ) ), relation ->
                     NTuple( 4,
                             relation[1],
                             relation[2],
                             [ One( k ), MinusOne( k ) ],
                             [ relation[3], relation[4] ] ) );
        
    end );
    
    SetDefiningTripleOfUnderlyingQuiver( kC, DefiningTripleOfUnderlyingQuiver( C ) );
    
    if CanCompute( C, "MorphismsOfExternalHom" ) then
        
        ##
        AddBasisOfExternalHom( kC,
          
          function ( kC, source, target )
            local k, C;
            
            k := UnderlyingRing( kC );
            C := UnderlyingCategory( kC );
            
            return List( MorphismsOfExternalHom( C, ObjectDatum( kC, source ), ObjectDatum( kC, target ) ),
                            m -> MorphismConstructor( kC, source, Pair( [ One( k ) ], [ m ] ), target ) );
            
        end );
        
        ##
        AddCoefficientsOfMorphism( kC,
          
          function ( kC, alpha )
            local k, C, supp, coef, external_hom, indices;
            
            k := UnderlyingRing( kC );
            C := UnderlyingCategory( kC );
            
            supp := SupportMorphisms( alpha );
            coef := CoefficientsList( alpha );
            
            external_hom := MorphismsOfExternalHom( C, ObjectDatum( kC, Source( alpha ) ), ObjectDatum( kC, Target( alpha ) ) );
            
            indices := List( supp, mor -> PositionProperty( external_hom, m -> IsCongruentForMorphisms( C, m, mor ) ) );
            
            return List( [ 1 .. Length( external_hom ) ],
                    function ( i )
                      local p;
                      
                      p := Position( indices, i );
                      
                      if p <> fail then
                          return coef[p];
                      else
                          return Zero( k );
                      fi;
                      
                    end );
            
        end );
         
    fi;
    
    INSTALL_VIEW_AND_DISPLAY_METHODS_IN_LINEAR_CLOSURES_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS( kC );
    
    Append( kC!.compiler_hints.category_attribute_names,
            [ "UnderlyingQuiver",
              "DefiningTripleOfUnderlyingQuiver",
              ] );
    
    Finalize( kC );
    
    return kC;
    
end ) );

##
InstallMethodWithCache( LinearClosure,
          [ IsCategoryOfRows, IsPathCategory ],
          
  FunctionWithNamedArguments(
  [
    [ "admissible_order", fail ],
    [ "colors", fail ]
  ],
  function ( CAP_NAMED_ARGUMENTS, rows, C )
    
    return LINEAR_CLOSURE_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS( rows, C :
                admissible_order := CAP_NAMED_ARGUMENTS.admissible_order,
                colors := CAP_NAMED_ARGUMENTS.colors );
    
end ) );

##
InstallOtherMethod( LinearClosure,
          [ IsHomalgRing, IsPathCategory ],
          
  FunctionWithNamedArguments(
  [
    [ "admissible_order", fail ],
    [ "colors", fail ]
  ],
  function ( CAP_NAMED_ARGUMENTS, k, C )
    
    return LinearClosure( CategoryOfRows( k ), C :
                admissible_order := CAP_NAMED_ARGUMENTS.admissible_order,
                colors := CAP_NAMED_ARGUMENTS.colors );
    
end ) );

##
InstallOtherMethod( \[\],
          [ IsHomalgRing, IsPathCategory ],
  
  function ( k, C )
    
    return LinearClosure( k, C );
    
end );

##
InstallOtherMethod( LinearClosure,
          [ IsCategoryOfRows, IsQuotientOfPathCategory ],
  
  function ( rows, C )
    
    return LINEAR_CLOSURE_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS( rows, C );
    
end );

##
InstallOtherMethod( LinearClosure,
          [ IsHomalgRing, IsQuotientOfPathCategory ],
  
  function ( k, C )
    
    return LinearClosure( CategoryOfRows( k ), C );
    
end );

##
InstallOtherMethod( \[\],
          [ IsHomalgRing, IsQuotientOfPathCategory ],
  
  function ( k, C )
    
    return LinearClosure( k, C );
    
end );

##
InstallMethodForCompilerForCAP( SetOfObjects,
        "for a linear closure category",
        [ IsLinearClosure ],
        
  function( cat )
    
    return SetOfObjectsOfCategory( cat );
    
end );

##
InstallMethodForCompilerForCAP( SetOfGeneratingMorphisms,
        "for a linear closure category",
        [ IsLinearClosure ],
        
  function( cat )
    
    return SetOfGeneratingMorphismsOfCategory( cat );
    
end );

#= comment for Julia
##
InstallOtherMethod( AssignSetOfObjects,
        [ IsLinearClosure, IsString ],
        
  function( A, label )
    local names, objects, func;
    
    if not ( IsPathCategory( UnderlyingCategory( A ) ) or IsQuotientOfPathCategory( UnderlyingCategory( A ) ) ) then
        TryNextMethod( );
    fi;
    
    names := LabelsOfObjects( UnderlyingQuiver( A ) );
    
    objects := SetOfObjects( A );
    
    func := function( name, o )
              
              if Int( name ) <> fail and label = "" then
                  Error( "The second argument should be a non-empty string" );
              fi;
              
              name := Concatenation( label, ReplacedString( name, "-", "m" ) );
              
              MakeReadWriteGlobal( name );
              
              DeclareSynonym( name, o );
              
              return 1;
              
            end;
            
    ListN( names, objects, func );
    
end );

##
InstallOtherMethod( AssignSetOfObjects,
        [ IsLinearClosure ],
        
  function( A )
    
    AssignSetOfObjects( A, "" );
    
end );

##
InstallOtherMethod( AssignSetOfGeneratingMorphisms,
        [ IsLinearClosure, IsString ],
        
  function( A, label )
    local names, morphisms, func;
    
    if not ( IsPathCategory( UnderlyingCategory( A ) ) or IsQuotientOfPathCategory( UnderlyingCategory( A ) ) ) then
        TryNextMethod( );
    fi;
    
    names := LabelsOfMorphisms( UnderlyingQuiver( A ) );
    
    morphisms := SetOfGeneratingMorphisms( A );
    
    func := function( name, m )
              
              if Int( name ) <> fail and label = "" then
                  Error( "The second argument should be a non-empty string" );
              fi;
              
              name := Concatenation( label, ReplacedString( name, "-", "m" ) );
              
              MakeReadWriteGlobal( name );
              
              DeclareSynonym( name, m );
              
              return 1;
              
            end;
            
    ListN( names, morphisms, func );
    
end );

##
InstallOtherMethod( AssignSetOfGeneratingMorphisms,
        [ IsLinearClosure ],
        
  function( A )
    
    AssignSetOfGeneratingMorphisms( A, "" );
    
end );
# =#

##
InstallGlobalFunction( "INSTALL_VIEW_AND_DISPLAY_METHODS_IN_LINEAR_CLOSURES_OF_PATH_CATEGORIES_OR_THEIR_QUOTIENTS",
  
  function ( kC )
    local C;
     
    C := UnderlyingCategory( kC );
    
    if IsQuotientOfPathCategory( C ) then
        
        C := AmbientCategory( C );
        
    fi;
    
    ##
    InstallMethod( ViewString,
              [ ObjectFilter( kC ) ],
      
      function ( obj )
        
        return ViewString( ObjectDatum( obj ) );
        
    end );
    
    ##
    InstallMethod( DisplayString,
              [ ObjectFilter( kC ) ],
      
      obj -> Concatenation( ViewString( obj ), "\n" )
    );
    
    ##
    InstallMethod( ViewString,
              [ MorphismFilter( kC ) ],
      
      function ( alpha )
        local kC, Q, bracket, coeffs, labels, datum_string;
        
        kC := CapCategory( alpha );
        
        Q := UnderlyingQuiver( C );
        
        bracket :=
          function( str )
            if Position( str, '+' ) = fail and Position( str, '-' ) = fail then
                return str;
            else
                return Concatenation( "(", str, ")" );
            fi;
        end;
        
        coeffs := List( CoefficientsList( alpha ), c -> bracket( Concatenation( kC!.colors.coeff, String( c ), kC!.colors.reset ) ) );
        
        labels := List( SupportMorphisms( alpha ), m -> ( str -> str{ [ 1 .. PositionSublist( str, Concatenation( Q!.colors.other, ":" ) ) - 1 ] } )( ViewString( m ) ) );
        
        if IsEmpty( labels ) then
            
            datum_string := Concatenation( kC!.colors.coeff, "0", kC!.colors.reset );
            
        else
            
            datum_string := JoinStringsWithSeparator( ListN( coeffs, labels, { c, l } -> Concatenation( c, "*", l ) ), Concatenation( kC!.colors.reset, " + " ) );
            
        fi;
        
        return Concatenation(
              datum_string,
              Q!.colors.other,
              ":",
              ViewString( UnderlyingOriginalObject( Source( alpha ) ) ),
              Q!.colors.other,
              " → ",
              ViewString( UnderlyingOriginalObject( Target( alpha ) ) ) );
          
    end );
    
    ##
    InstallMethod( DisplayString,
              [ MorphismFilter( kC ) ],
      
      mor -> Concatenation( ViewString( mor ), "\n" )
    );
    
end );

##
InstallOtherMethod( \/,
          [ IsString, IsLinearClosure ],
  
  function ( name, kC )
    local cell;
    
    cell := UnderlyingCategory( kC ).( name );
    
    if IsCapCategoryObject( cell ) then
        
        return ObjectConstructor( kC, cell );
        
    else
        
        return MorphismConstructor( kC,
                    ObjectConstructor( kC, Source( cell ) ),
                    Pair( [ One( UnderlyingRing( kC ) ) ], [ cell ] ),
                    ObjectConstructor( kC, Target( cell ) ) );
        
    fi;
    
end );

##
#= comment for Julia
##
INSTALL_DOT_METHOD( IsLinearClosure );
# =#

##
InstallMethod( DatumOfCellAsEvaluatableString,
        [ IsLinearClosureMorphism, IsList ],
        
  function( mor, list_of_evaluatable_strings )
    local datum;
    
    datum := MorphismDatum( mor );
    
    return Concatenation(
                   "Pair( ", String( datum[1] ),
                   ", [ ",
                   JoinStringsWithSeparator( List( datum[2], e -> CellAsEvaluatableString( e, list_of_evaluatable_strings ) ), ", " ),
                   " ] )" );
    
end );

##
InstallMethodForCompilerForCAP( ExtendFunctorToAlgebroidData,
        "for a two categories and a pair of functions",
        [ IsLinearClosure, IsList, IsCapCategory ],
        
  function( LC, pair_of_funcs, category )
    local functor_on_objects, functor_on_morphisms,
          extended_functor_on_objects, extended_functor_on_morphisms;
    
    functor_on_objects := pair_of_funcs[1];
    functor_on_morphisms := pair_of_funcs[2];
    
    ## the code below is the doctrine-specific ur-algorithm for categories
    
    extended_functor_on_objects :=
      function( objLC )
        local objC;
        
        objC := ObjectDatum( LC, objLC );
        
        return functor_on_objects( objC );
        
    end;
    
    extended_functor_on_morphisms :=
      function( source, morLC, target )
        local morC;
        
        morC := MorphismDatum( LC, morLC );
        
        return LinearCombinationOfMorphisms( category,
                       source,
                       morC[1], ## coeffs
                       List( morC[2], mor ->
                             functor_on_morphisms(
                                     functor_on_objects( Source( mor ) ),
                                     mor,
                                     functor_on_objects( Target( mor ) ) ) ),
                       target );
        
    end;
    
    return Triple( LC,
                   Pair( extended_functor_on_objects, extended_functor_on_morphisms ),
                   category );
    
end );

##
InstallMethodForCompilerForCAP( EvaluateLinearClosureEndomorphism,
        "for a linear closure category, a morphism therein, a linear category, an object therein, and a list of endomorphisms thereof",
        [ IsLinearClosure, IsLinearClosureMorphism, IsCapCategory, IsCapCategoryObject, IsList ],
        
  function( linear_closure, morphism, V, rep_obj, rep_mors )
    local functor_on_obj, functor_on_mors, functor;
    
    functor_on_obj :=
      function( objC )
        
        return rep_obj;
        
    end;
    
    functor_on_mors :=
      function( source, morC, target )
        
        return PreComposeList( source, rep_mors{MorphismIndices( morC )}, target );
        
    end;
    
    functor := ExtendFunctorToAlgebroidData( linear_closure,
                       Pair( functor_on_obj, functor_on_mors ),
                       V );
    
    return functor[2][2]( rep_obj, morphism, rep_obj );
    
end );

##
InstallOtherMethod( IsAdmissibleAlgebroid,
        [ IsLinearClosureOfPathCategory ],
  
  function( kC )
    local kC_op, is_admissible;
    
    if HasOppositeOfObjectFiniteCategory( kC ) then
        
        kC_op := OppositeOfObjectFiniteCategory( kC );
        
        if HasIsAdmissibleAlgebroid( kC_op ) then
            return IsAdmissibleAlgebroid( kC_op );
        fi;
        
    fi;
    
    is_admissible := HasFiniteNumberOfMacaulayMorphisms( UnderlyingCategory( kC ), [] );
    
    if HasOppositeOfObjectFiniteCategory( kC ) then
        
        kC_op := OppositeOfObjectFiniteCategory( kC );
        
        SetIsAdmissibleAlgebroid( kC_op, is_admissible );
        
    fi;
    
    return is_admissible;
    
end );

##
InstallOtherMethod( IsAdmissibleAlgebroid,
        [ IsLinearClosureOfQuotientOfPathCategory ],
  
  function( kC )
    local kC_op, C, P, k, kP, objs_kP, rels, rel_mors, quo_kP, is_admissible;
    
    if HasOppositeOfObjectFiniteCategory( kC ) then
        
        kC_op := OppositeOfObjectFiniteCategory( kC );
        
        if HasIsAdmissibleAlgebroid( kC_op ) then
            return IsAdmissibleAlgebroid( kC_op );
        fi;
        
    fi;
    
    C := UnderlyingCategory( kC );
    
    P := AmbientCategory( C );
    
    k := UnderlyingRing( kC );
    
    kP := LinearClosure( k, P );
    
    objs_kP := CallFuncListAtRuntime( SetOfObjects, [ kP ] );
    
    rels := DefiningRelations( C );
    
    rel_mors := List( rels, pair ->
        CallFuncListAtRuntime( SubtractionForMorphisms,
            [ kP,
              CallFuncListAtRuntime(
                    MorphismConstructor, [ kP,
                    objs_kP[ObjectIndex( Source( pair[1] ) )],
                    Pair( [ One( k ) ], [ pair[1] ] ),
                    objs_kP[ObjectIndex( Target( pair[1] ) )] ] ),
              CallFuncListAtRuntime(
                    MorphismConstructor, [ kP,
                    objs_kP[ObjectIndex( Source( pair[2] ) )],
                    Pair( [ One( k ) ], [ pair[2] ] ),
                    objs_kP[ObjectIndex( Target( pair[2] ) )] ] ) ] ) );
    
    quo_kP := CallFuncListAtRuntime( QuotientCategory, [ kP, rel_mors ] );
    
    is_admissible := CallFuncListAtRuntime( IsAdmissibleAlgebroid, [ quo_kP ] );
    
    if HasOppositeOfObjectFiniteCategory( kC ) then
        
        kC_op := OppositeOfObjectFiniteCategory( kC );
        
        SetIsAdmissibleAlgebroid( kC_op, is_admissible );
        
    fi;
    
    return is_admissible;
    
end );
