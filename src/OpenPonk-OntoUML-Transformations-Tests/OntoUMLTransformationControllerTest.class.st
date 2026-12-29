"
Unit tests verifying full-model OntoUML-to-UML transformation orchestration and element mapping on the transformation controller.
"
Class {
	#name : 'OntoUMLTransformationControllerTest',
	#superclass : 'OntoUMLAbstractTransformationTest',
	#category : 'OpenPonk-OntoUML-Transformations-Tests-Controllers',
	#package : 'OpenPonk-OntoUML-Transformations-Tests',
	#tag : 'Controllers'
}

{ #category : 'utilities' }
OntoUMLTransformationControllerTest >> buildSampleOntoUMLPackage [

	| sourcePackage personClass studentClass employeeClass subKindClass beerClass alcoholClass regularAssociation subQuantityAssociation selfAssociation |
	sourcePackage := OPUMLPackage new name: 'Sample OntoUML'.
	personClass := self newStereotypedClassNamed: 'Person' stereotype: OntoUMLKind new.
	OPUMLProperty new
		name: 'fullName';
		owningClass: personClass.
	OPUMLOperation new
		name: 'identify';
		owningClass: personClass.
	studentClass := self newStereotypedClassNamed: 'Student' stereotype: OntoUMLRole new.
	employeeClass := self newStereotypedClassNamed: 'Employee' stereotype: OntoUMLRole new.
	subKindClass := self newStereotypedClassNamed: 'Adult' stereotype: OntoUMLSubKind new.
	beerClass := self newStereotypedClassNamed: 'Beer' stereotype: OntoUMLQuantity new.
	alcoholClass := self newStereotypedClassNamed: 'Alcohol' stereotype: OntoUMLQuantity new.
	OPUMLGeneralization new
		general: personClass;
		specific: subKindClass.
	regularAssociation := self createAssociationFrom: personClass to: beerClass with: OntoUMLMaterial new.
	regularAssociation name: 'drinks'.
	subQuantityAssociation := self createAssociationFrom: beerClass to: alcoholClass with: OntoUMLSubQuantityOf new.
	subQuantityAssociation memberEnds second aggregation: OPUMLAggregationKind composite.
	selfAssociation := (self createAssociationFrom: personClass to: personClass)
		                   name: 'knows';
		                   yourself.
	sourcePackage packagedElements addAll: {
			personClass.
			studentClass.
			employeeClass.
			subKindClass.
			beerClass.
			alcoholClass.
			regularAssociation.
			subQuantityAssociation.
			selfAssociation.
			(self newDisjointGeneralizationSetNamed: 'personRoles' general: personClass specifics: {
					 studentClass.
					 employeeClass }) }.
	^ sourcePackage
]

{ #category : 'utilities' }
OntoUMLTransformationControllerTest >> collectValidationWarningsIn: aUMLPackage [

	| validationWarnings |
	validationWarnings := OrderedCollection new.
	[
		aUMLPackage packagedElements
			select: [ :each | each isKindOf: OPUMLAssociation ]
			thenDo: [ :association | (OPUmlAssociationViewModel new model: association) validate ].
		aUMLPackage packagedElements select: [ :each | each isKindOf: OPUMLClass ] thenDo: [ :eachClass |
				eachClass ownedAttributes do: [ :property | (OPUmlClassPropertyViewModel new model: property) validate ].
				eachClass ownedOperations do: [ :operation | (OPUmlOperationViewModel new model: operation) validate ] ] ]
		on: OPModelInvalid
		do: [ :warning |
				validationWarnings add: warning messageText.
				warning resume ].
	^ validationWarnings
]

{ #category : 'utilities' }
OntoUMLTransformationControllerTest >> newDisjointGeneralizationSetNamed: aName general: aGeneralClass specifics: aSpecificClasses [

	| generalizationSet |
	generalizationSet := OPUMLGeneralizationSet new
		                     name: aName;
		                     isDisjoint: true;
		                     yourself.
	generalizationSet generalizations addAll: (aSpecificClasses collect: [ :specificClass |
				 OPUMLGeneralization new
					 general: aGeneralClass;
					 specific: specificClass;
					 yourself ]).
	^ generalizationSet
]

{ #category : 'utilities' }
OntoUMLTransformationControllerTest >> newStereotypedClassNamed: aName stereotype: aStereotype [

	^ OPUMLClass new
		  name: aName;
		  applyStereotype: aStereotype;
		  yourself
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testControllerAccessorsAndElementRegistration [

	| controller originalElements sourceElement transformedElement extraElement |
	controller := OntoUMLTransformationController new.
	sourceElement := OPUMLClass new name: 'Source'.
	transformedElement := OPUMLClass new name: 'Transformed'.
	extraElement := OPUMLAssociation new name: 'Extra'.
	originalElements := { sourceElement }.

	controller originalModel: originalElements.
	controller addTransformationLinkBetween: sourceElement and: transformedElement.
	controller addElementToTransformedModel: transformedElement.
	controller addElementToTransformedModel: extraElement.

	self assert: controller originalModel identicalTo: originalElements.
	self assert: (controller getTransformedElementFrom: sourceElement) identicalTo: transformedElement.
	self assert: controller transformedElements size equals: 1.
	self assertCollection: controller transformedModel packagedElements hasSameElements: {
			transformedElement.
			extraElement }
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testInitializationCreatesEmptyTransformedModelAndMap [

	| controller |
	controller := OntoUMLTransformationController new.
	self assert: controller transformedModel class identicalTo: OPUMLPackage.
	self assert: controller transformedModel name equals: 'UML Model'.
	self assertEmpty: controller transformedModel packagedElements.
	self assertEmpty: controller transformedElements.
	self assert: controller originalModel identicalTo: nil
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testTransformModelOmitsDerivationInBothPackageOrders [

	| buildAndTransform normalResult reversedResult |
	buildAndTransform := [ :derivationFirst |
		                     | sourcePackage relatorClass endurantA endurantB mediationA mediationB material derivation |
		                     sourcePackage := OPUMLPackage new name: 'Relator OntoUML'.
		                     relatorClass := self newStereotypedClassNamed: 'Relator' stereotype: OntoUMLRelator new.
		                     endurantA := self newStereotypedClassNamed: 'EndurantA' stereotype: OntoUMLKind new.
		                     endurantB := self newStereotypedClassNamed: 'EndurantB' stereotype: OntoUMLKind new.
		                     mediationA := (self createAssociationFrom: relatorClass to: endurantA with: OntoUMLMediation new)
			                                   name: 'mediationA';
			                                   yourself.
		                     mediationB := (self createAssociationFrom: relatorClass to: endurantB with: OntoUMLMediation new)
			                                   name: 'mediationB';
			                                   yourself.
		                     material := (self createAssociationFrom: endurantA to: endurantB with: OntoUMLMaterial new)
			                                 name: 'material';
			                                 yourself.
		                     derivation := (self createAssociationFrom: relatorClass to: material with: OntoUMLDerivation new)
			                                   name: 'derivation';
			                                   yourself.
		                     sourcePackage packagedElements addAll: (derivationFirst
				                      ifTrue: [
						                      {
							                      relatorClass.
							                      endurantA.
							                      endurantB.
							                      derivation.
							                      mediationA.
							                      mediationB.
							                      material } ]
				                      ifFalse: [
						                      {
							                      relatorClass.
							                      endurantA.
							                      endurantB.
							                      mediationA.
							                      mediationB.
							                      material.
							                      derivation } ]).
		                     OntoUMLTransformationController transformModel: sourcePackage ].

	normalResult := buildAndTransform value: false.
	reversedResult := buildAndTransform value: true.
	{
		normalResult.
		reversedResult } do: [ :eachResult |
			| transformedClasses transformedAssociations |
			transformedClasses := eachResult packagedElements select: [ :each | each isKindOf: OPUMLClass ].
			transformedAssociations := eachResult packagedElements select: [ :each | each isKindOf: OPUMLAssociation ].
			self assertCollection: (transformedClasses collect: #name) hasSameElements: #( 'Relator' 'EndurantA' 'EndurantB' ).
			self assertCollection: (transformedAssociations collect: #name) hasSameElements: #( 'mediationA' 'mediationB' 'material' ).
			self assertEmpty: (self collectValidationWarningsIn: eachResult) ]
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testTransformModelPreservesNestedPackagesAndCrossPackageRelations [

	| sourcePackage domainPackage subdomainPackage personClass adultClass carClass ownsAssociation crossAssociation genSet resultModel transformedDomain transformedSubdomain transformedPerson transformedAdult transformedCar transformedOwns transformedCross |
	sourcePackage := OPUMLPackage new name: 'Root OntoUML'.
	sourcePackage packagedElements add: OPUmlCommonTypesFactory new commonTypesPackage.
	domainPackage := OPUMLPackage new
		                 name: 'Domain';
		                 visibility: OPUMLVisibilityKind public;
		                 ownedComments: { (OPUMLComment new body: 'Domain package') };
		                 yourself.
	subdomainPackage := OPUMLPackage new
		                    name: 'Vehicles';
		                    yourself.
	personClass := self newStereotypedClassNamed: 'Person' stereotype: OntoUMLKind new.
	adultClass := self newStereotypedClassNamed: 'Adult' stereotype: OntoUMLSubKind new.
	carClass := self newStereotypedClassNamed: 'Car' stereotype: OntoUMLKind new.
	OPUMLGeneralization new
		general: personClass;
		specific: adultClass.
	ownsAssociation := (self createAssociationFrom: personClass to: carClass with: OntoUMLMaterial new)
		                   name: 'owns';
		                   yourself.
	crossAssociation := (self createAssociationFrom: adultClass to: carClass)
		                    name: 'drives';
		                    yourself.
	genSet := self
		          newDisjointGeneralizationSetNamed: 'personKinds'
		          general: personClass
		          specifics: { (self newStereotypedClassNamed: 'Driver' stereotype: OntoUMLRole new) }.
	domainPackage packagedElements addAll: {
			personClass.
			adultClass.
			genSet generalizations first specific.
			genSet.
			crossAssociation.
			subdomainPackage }.
	subdomainPackage packagedElements addAll: {
			carClass.
			ownsAssociation }.
	sourcePackage packagedElements add: domainPackage.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.

	self assert: resultModel nestedPackages size equals: 1.
	transformedDomain := resultModel nestedPackages first.
	self assert: transformedDomain name equals: 'Domain'.
	self assert: transformedDomain visibility equals: OPUMLVisibilityKind public.
	self assert: transformedDomain ownedComments first body equals: 'Domain package'.
	self assert: transformedDomain nestedPackages size equals: 1.
	transformedSubdomain := transformedDomain nestedPackages first.
	self assert: transformedSubdomain name equals: 'Vehicles'.

	self
		assertCollection: (transformedDomain packagedElements select: [ :each | each isKindOf: OPUMLClass ] thenCollect: #name)
		hasSameElements: #( 'Person' 'Adult' 'Driver' ).
	self
		assertCollection: (transformedSubdomain packagedElements select: [ :each | each isKindOf: OPUMLClass ] thenCollect: #name)
		hasSameElements: #( 'Car' ).

	transformedPerson := transformedDomain packagedElements detect: [ :each |
		                     (each isKindOf: OPUMLClass) and: [ each name = 'Person' ] ].
	transformedAdult := transformedDomain packagedElements detect: [ :each |
		                    (each isKindOf: OPUMLClass) and: [ each name = 'Adult' ] ].
	transformedCar := transformedSubdomain packagedElements detect: [ :each | (each isKindOf: OPUMLClass) and: [ each name = 'Car' ] ].
	self assert: transformedAdult generalizations size equals: 1.
	self assert: transformedAdult generalizations first general identicalTo: transformedPerson.

	transformedCross := transformedDomain packagedElements detect: [ :each |
		                    (each isKindOf: OPUMLAssociation) and: [ each name = 'drives' ] ].
	self assert: transformedCross memberEnds first type identicalTo: transformedAdult.
	self assert: transformedCross memberEnds second type identicalTo: transformedCar.

	transformedOwns := transformedSubdomain packagedElements detect: [ :each |
		                   (each isKindOf: OPUMLAssociation) and: [ each name = 'owns' ] ].
	self assert: transformedOwns memberEnds first type identicalTo: transformedPerson.
	self assert: transformedOwns memberEnds second type identicalTo: transformedCar.

	self
		assert:
		(transformedDomain packagedElements count: [ :each | (each isKindOf: OPUMLAssociation) and: [ each name = 'personKinds - XOR' ] ])
		equals: 1.
	self assertEmpty: (self collectValidationWarningsIn: transformedDomain).
	self assertEmpty: (self collectValidationWarningsIn: transformedSubdomain)
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testTransformModelPreservesStandaloneEnumerationsAndAssociationsToEnumerations [

	| sourcePackage subPackage orderClass statusEnum nestedEnum statusAssociation resultModel transformedOrder transformedStatus transformedAssociation transformedSub transformedNestedEnum |
	sourcePackage := OPUMLPackage new name: 'Enum OntoUML'.
	subPackage := OPUMLPackage new name: 'Catalog'.
	orderClass := self newStereotypedClassNamed: 'Order' stereotype: OntoUMLKind new.
	statusEnum := OPUMLEnumeration new
		              name: 'OrderStatus';
		              visibility: OPUMLVisibilityKind public;
		              ownedComments: { (OPUMLComment new body: 'Order lifecycle status') };
		              yourself.
	statusEnum ownedLiterals
		add: (OPUMLEnumerationLiteral new
				 name: 'Open';
				 yourself);
		add: (OPUMLEnumerationLiteral new
				 name: 'Closed';
				 yourself).
	nestedEnum := OPUMLEnumeration new
		              name: 'Priority';
		              yourself.
	nestedEnum ownedLiterals add: (OPUMLEnumerationLiteral new
			 name: 'High';
			 yourself).
	statusAssociation := (self createAssociationFrom: orderClass to: statusEnum)
		                     name: 'hasStatus';
		                     yourself.
	subPackage packagedElements add: nestedEnum.
	sourcePackage packagedElements addAll: {
			orderClass.
			statusEnum.
			statusAssociation.
			subPackage }.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.

	transformedOrder := resultModel packagedElements detect: [ :each | (each isKindOf: OPUMLClass) and: [ each name = 'Order' ] ].
	transformedStatus := resultModel packagedElements
		                     detect: [ :each | (each isKindOf: OPUMLEnumeration) and: [ each name = 'OrderStatus' ] ]
		                     ifNone: [ nil ].
	self deny: transformedStatus identicalTo: nil.
	self deny: transformedStatus identicalTo: statusEnum.
	self assert: transformedStatus visibility equals: OPUMLVisibilityKind public.
	self assert: transformedStatus ownedComments first body equals: 'Order lifecycle status'.
	self assertCollection: (transformedStatus ownedLiterals collect: #name) hasSameElements: #( 'Open' 'Closed' ).

	transformedAssociation := resultModel packagedElements
		                          detect: [ :each | (each isKindOf: OPUMLAssociation) and: [ each name = 'hasStatus' ] ]
		                          ifNone: [ nil ].
	self deny: transformedAssociation identicalTo: nil.
	self assert: transformedAssociation memberEnds first type identicalTo: transformedOrder.
	self assert: transformedAssociation memberEnds second type identicalTo: transformedStatus.

	transformedSub := resultModel nestedPackages detect: [ :each | each name = 'Catalog' ].
	transformedNestedEnum := transformedSub packagedElements
		                         detect: [ :each | (each isKindOf: OPUMLEnumeration) and: [ each name = 'Priority' ] ]
		                         ifNone: [ nil ].
	self deny: transformedNestedEnum identicalTo: nil.
	self assertCollection: (transformedNestedEnum ownedLiterals collect: #name) hasSameElements: #( 'High' ).
	self assertEmpty: (self collectValidationWarningsIn: resultModel)
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testTransformModelSkipsAssociationTargetingSkippedDerivation [

	| sourcePackage relatorClass endurantA endurantB materialAssociation derivationAssociation linkToDerivation resultModel transformedAssociations |
	sourcePackage := OPUMLPackage new name: 'Skipped Target'.
	relatorClass := self newStereotypedClassNamed: 'Marriage' stereotype: OntoUMLRelator new.
	endurantA := self newStereotypedClassNamed: 'PersonA' stereotype: OntoUMLKind new.
	endurantB := self newStereotypedClassNamed: 'PersonB' stereotype: OntoUMLKind new.
	materialAssociation := (self createAssociationFrom: endurantA to: endurantB with: OntoUMLMaterial new)
		                       name: 'marriedTo';
		                       yourself.
	derivationAssociation := (self createAssociationFrom: relatorClass to: materialAssociation with: OntoUMLDerivation new)
		                         name: 'derivesMarriage';
		                         yourself.
	linkToDerivation := (self createAssociationFrom: relatorClass to: derivationAssociation)
		                    name: 'aboutDerivation';
		                    yourself.
	sourcePackage packagedElements addAll: {
			relatorClass.
			endurantA.
			endurantB.
			materialAssociation.
			derivationAssociation.
			linkToDerivation }.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.
	transformedAssociations := resultModel packagedElements select: [ :each | each isKindOf: OPUMLAssociation ].
	self assertCollection: (transformedAssociations collect: #name) hasSameElements: #( 'marriedTo' ).
	self assertEmpty: (self collectValidationWarningsIn: resultModel)
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testTransformModelTransformsAssociationTargetingAssociationRegardlessOfOrder [

	| sourcePackage relatorClass endurantA endurantB material linkToMaterial resultModel transformedAssociations transformedMaterial transformedLink |
	sourcePackage := OPUMLPackage new name: 'Association Target Order'.
	relatorClass := self newStereotypedClassNamed: 'Relator' stereotype: OntoUMLKind new.
	endurantA := self newStereotypedClassNamed: 'EndurantA' stereotype: OntoUMLKind new.
	endurantB := self newStereotypedClassNamed: 'EndurantB' stereotype: OntoUMLKind new.
	material := (self createAssociationFrom: endurantA to: endurantB with: OntoUMLMaterial new)
		            name: 'material';
		            yourself.
	linkToMaterial := (self createAssociationFrom: relatorClass to: material)
		                  name: 'linkToMaterial';
		                  yourself.
	linkToMaterial navigableOwnedEnds add: linkToMaterial memberEnds first.
	sourcePackage packagedElements addAll: {
			relatorClass.
			endurantA.
			endurantB.
			linkToMaterial.
			material }.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.
	transformedAssociations := resultModel packagedElements select: [ :each | each isKindOf: OPUMLAssociation ].
	self assertCollection: (transformedAssociations collect: #name) hasSameElements: #( 'material' 'linkToMaterial' ).
	transformedMaterial := transformedAssociations detect: [ :each | each name = 'material' ].
	transformedLink := transformedAssociations detect: [ :each | each name = 'linkToMaterial' ].
	self assert: transformedLink memberEnds second type identicalTo: transformedMaterial.
	self assert: transformedLink navigableOwnedEnds size equals: 1.
	self assert: transformedLink navigableOwnedEnds first identicalTo: transformedLink memberEnds first.
	self assertEmpty: (self collectValidationWarningsIn: resultModel)
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testTransformModelTransformsFullOntoUMLPackage [

	| sourcePackage resultModel transformedClasses transformedAssociations transformedGeneralizations personClass |
	sourcePackage := self buildSampleOntoUMLPackage.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.

	self assert: OntoUMLGeneralizationSetTransformer savedTransformation identicalTo: nil.
	self assert: resultModel class identicalTo: OPUMLPackage.
	self assert: resultModel name equals: 'UML Model'.

	transformedClasses := resultModel packagedElements select: [ :each | each isKindOf: OPUMLClass ].
	transformedAssociations := resultModel packagedElements select: [ :each | each isKindOf: OPUMLAssociation ].
	transformedGeneralizations := transformedClasses flatCollect: #generalizations.

	self
		assertCollection: (transformedClasses collect: #name)
		hasSameElements: #( 'Person' 'Student' 'Employee' 'Adult' 'Beer' 'Alcohol' ).
	personClass := transformedClasses detect: [ :each | each name = 'Person' ].
	self assertCollection: (personClass ownedAttributes collect: #name) includesAll: #( 'fullName' ).
	self assertCollection: (personClass ownedOperations collect: #name) hasSameElements: #( 'identify' ).
	self
		assertCollection: (transformedAssociations collect: #name)
		hasSameElements: #( 'drinks' 'knows' 'containment' 'personRoles - XOR' 'personRoles - XOR' ).
	self assertEmpty: (resultModel packagedElements select: [ :each | each isKindOf: OPUMLGeneralization ]).
	self assert: transformedGeneralizations size equals: 1.
	self assert: transformedGeneralizations first specific name equals: 'Adult'.
	self assert: transformedGeneralizations first general name equals: 'Person'.
	self assertEmpty: (self collectValidationWarningsIn: resultModel)
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testTransformModelTransformsSelfAssociation [

	| sourcePackage personClass selfMaterial resultModel transformedAssociations transformedPerson |
	sourcePackage := OPUMLPackage new name: 'Self Association'.
	personClass := self newStereotypedClassNamed: 'Person' stereotype: OntoUMLKind new.
	selfMaterial := (self createAssociationFrom: personClass to: personClass with: OntoUMLMaterial new)
		                name: 'knows';
		                yourself.
	sourcePackage packagedElements addAll: {
			personClass.
			selfMaterial }.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.
	transformedPerson := resultModel packagedElements detect: [ :each | each isKindOf: OPUMLClass ].
	transformedAssociations := resultModel packagedElements select: [ :each | each isKindOf: OPUMLAssociation ].
	self assert: transformedAssociations size equals: 1.
	self assert: transformedAssociations first name equals: 'knows'.
	self assert: transformedAssociations first memberEnds first type identicalTo: transformedPerson.
	self assert: transformedAssociations first memberEnds second type identicalTo: transformedPerson.
	self assertEmpty: (self collectValidationWarningsIn: resultModel)
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testTransformReturnsNilWhenCancelled [

	| sourcePackage generalClass specificA specificB genSetA genSetB controller result |
	sourcePackage := OPUMLPackage new name: 'Cancelled Transformation'.
	generalClass := self newStereotypedClassNamed: 'Person' stereotype: OntoUMLKind new.
	specificA := self newStereotypedClassNamed: 'SubA' stereotype: OntoUMLSubKind new.
	specificB := self newStereotypedClassNamed: 'SubB' stereotype: OntoUMLSubKind new.
	genSetA := (self newDisjointGeneralizationSetNamed: 'gsA' general: generalClass specifics: { specificA })
		           isDisjoint: false;
		           yourself.
	genSetB := (self newDisjointGeneralizationSetNamed: 'gsB' general: generalClass specifics: { specificB })
		           isDisjoint: false;
		           yourself.
	sourcePackage packagedElements addAll: {
			generalClass.
			specificA.
			specificB.
			genSetA.
			genSetB }.

	controller := OntoUMLTransformationController new.
	controller originalModel: sourcePackage packagedElements.
	controller cancel.
	result := controller transform.

	self assert: result identicalTo: nil.
	self assert: controller isCancelled description: 'Cancelled controller must remain marked as cancelled'
]

{ #category : 'tests' }
OntoUMLTransformationControllerTest >> testTransformSortalGenSetStopsProcessingRemainingGroupsAfterCancel [

	| generalClass subKindClass phaseClass generalizationSet controller transformer result |
	generalClass := self newStereotypedClassNamed: 'Person' stereotype: OntoUMLKind new.
	subKindClass := self newStereotypedClassNamed: 'Adult' stereotype: OntoUMLSubKind new.
	phaseClass := self newStereotypedClassNamed: 'Young' stereotype: OntoUMLPhase new.
	generalizationSet := (self newDisjointGeneralizationSetNamed: 'mixed' general: generalClass specifics: {
				                      phaseClass.
				                      subKindClass })
		                     isDisjoint: false;
		                     yourself.
	controller := OntoUMLTransformationController new.
	controller
		addTransformationLinkBetween: generalClass and: (OPUMLClass new name: 'Person');
		addTransformationLinkBetween: subKindClass and: (OPUMLClass new name: 'Adult');
		addTransformationLinkBetween: phaseClass and: (OPUMLClass new name: 'Young');
		cancel.
	transformer := OntoUMLGeneralizationSetTransformer new
		               controller: controller;
		               transformed: generalizationSet;
		               yourself.

	result := transformer transform.

	self assert: (result allSatisfy: #isEmpty) description: 'Cancelled sortal generalization set must not transform groups'.
	self assertEmpty: controller transformedModel packagedElements
]
