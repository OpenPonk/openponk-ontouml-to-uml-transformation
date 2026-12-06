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
OntoUMLTransformationControllerTest >> testTransformModelSkipsAssociationTargetingSkippedSelfAssociation [

	| sourcePackage relatorClass personClass selfMaterial linkToSelfMaterial resultModel transformedAssociations |
	sourcePackage := OPUMLPackage new name: 'Skipped Target'.
	relatorClass := self newStereotypedClassNamed: 'Marriage' stereotype: OntoUMLRelator new.
	personClass := self newStereotypedClassNamed: 'Person' stereotype: OntoUMLKind new.
	selfMaterial := (self createAssociationFrom: personClass to: personClass with: OntoUMLMaterial new)
		                name: 'marriedTo';
		                yourself.
	linkToSelfMaterial := (self createAssociationFrom: relatorClass to: selfMaterial)
		                      name: 'aboutMarriage';
		                      yourself.
	sourcePackage packagedElements addAll: {
			relatorClass.
			personClass.
			selfMaterial.
			linkToSelfMaterial }.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.
	transformedAssociations := resultModel packagedElements select: [ :each | each isKindOf: OPUMLAssociation ].
	self assertEmpty: transformedAssociations.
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
		hasSameElements: #( 'drinks' 'containment' 'personRoles - XOR' 'personRoles - XOR' ).
	self assertEmpty: (resultModel packagedElements select: [ :each | each isKindOf: OPUMLGeneralization ]).
	self assert: transformedGeneralizations size equals: 1.
	self assert: transformedGeneralizations first specific name equals: 'Adult'.
	self assert: transformedGeneralizations first general name equals: 'Person'.
	self assertEmpty: (self collectValidationWarningsIn: resultModel)
]
