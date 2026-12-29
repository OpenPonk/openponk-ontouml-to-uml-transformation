"
I orchestrate the transformation of a complete OntoUML model into a standard UML model. I manage the mapping between original and transformed elements and dispatch specific transformers for classes, associations, generalizations, and generalization sets.
"
Class {
	#name : 'OntoUMLTransformationController',
	#superclass : 'Object',
	#instVars : [
		'originalModel',
		'transformedModel',
		'transformedElements',
		'isCancelled'
	],
	#category : 'OpenPonk-OntoUML-Transformations-Controllers',
	#package : 'OpenPonk-OntoUML-Transformations',
	#tag : 'Controllers'
}

{ #category : 'transforming' }
OntoUMLTransformationController class >> transformModel: aModel [
	| instance |
	instance := self new.
	instance originalModel: aModel packagedElements.
	^ instance transform.
]

{ #category : 'accessing' }
OntoUMLTransformationController >> addElementToTransformedModel: aElement [
	transformedModel packagedElements add: aElement.
]

{ #category : 'accessing' }
OntoUMLTransformationController >> addTransformationLinkBetween: aOriginalElement and: aTransformedElement [

	transformedElements add: aOriginalElement -> aTransformedElement
]

{ #category : 'accessing' }
OntoUMLTransformationController >> addTransformedElement: aTransformedElement forOriginal: anOriginalElement [

	(self targetPackageFor: anOriginalElement) packagedElements add: aTransformedElement
]

{ #category : 'actions' }
OntoUMLTransformationController >> cancel [

	isCancelled := true
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> collectSourceElementsFrom: aCollection into: aTargetCollection parentPackage: aTransformedPackage [

	aCollection do: [ :eachElement |
			(eachElement isKindOf: OPUMLPackage)
				ifTrue: [
						eachElement name = OPUmlCommonTypesFactory commonTypesPackageName ifFalse: [
								| transformedPackage |
								transformedPackage := self copyPackage: eachElement.
								self addTransformationLinkBetween: eachElement and: transformedPackage.
								aTransformedPackage packagedElements add: transformedPackage.
								self collectSourceElementsFrom: eachElement packagedElements into: aTargetCollection parentPackage: transformedPackage ] ]
				ifFalse: [ aTargetCollection add: eachElement ] ]
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> copyEnumerationType: anEnumeration [

	| copiedEnumeration |
	copiedEnumeration := OPUMLEnumeration new
		                     name: anEnumeration name;
		                     visibility: anEnumeration visibility;
		                     isAbstract: anEnumeration isAbstract;
		                     ownedLiterals: (anEnumeration ownedLiterals collect: [ :eachLiteral |
						                      OPUMLEnumerationLiteral new
							                      name: eachLiteral name;
							                      visibility: eachLiteral visibility;
							                      yourself ]);
		                     ownedComments: (anEnumeration ownedComments collect: [ :eachComment |
					                      OPUMLComment new
						                      body: eachComment body;
						                      yourself ]);
		                     yourself.
	self addTransformationLinkBetween: anEnumeration and: copiedEnumeration.
	self addTransformedElement: copiedEnumeration forOriginal: anEnumeration.
	^ copiedEnumeration
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> copyPackage: aPackage [

	^ OPUMLPackage new
		  name: aPackage name;
		  visibility: aPackage visibility;
		  ownedComments: (aPackage ownedComments collect: [ :eachComment |
						   OPUMLComment new
							   body: eachComment body;
							   yourself ]);
		  yourself
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> ensureCommonTypesPackage [

	^ transformedModel nestedPackages detect: [ :each | each name = OPUmlCommonTypesFactory commonTypesPackageName ] ifNone: [
			  | createdPackage |
			  createdPackage := OPUmlCommonTypesFactory new commonTypesPackage.
			  transformedModel packagedElements add: createdPackage.
			  createdPackage ]
]

{ #category : 'accessing' }
OntoUMLTransformationController >> getTransformedElementFrom: aOriginalElement [

	^ transformedElements at: aOriginalElement
]

{ #category : 'testing' }
OntoUMLTransformationController >> hasTransformedElementFor: aOriginalElement [

	^ transformedElements includesKey: aOriginalElement
]

{ #category : 'initialization' }
OntoUMLTransformationController >> initialize [

	super initialize.
	self initializeTransformedModel.
	transformedElements := Dictionary new.
	isCancelled := false
]

{ #category : 'initialization' }
OntoUMLTransformationController >> initializeTransformedModel [
	transformedModel := OPUMLPackage new name: 'UML Model'.
]

{ #category : 'testing' }
OntoUMLTransformationController >> isCancelled [

	^ isCancelled
]

{ #category : 'accessing' }
OntoUMLTransformationController >> originalModel [

	^ originalModel
]

{ #category : 'accessing' }
OntoUMLTransformationController >> originalModel: anObject [

	originalModel := anObject
]

{ #category : 'transforming' }
OntoUMLTransformationController >> resolveTransformedType: aType [

	| isCommonType copiedType |
	aType ifNil: [ ^ nil ].
	(self hasTransformedElementFor: aType) ifTrue: [ ^ self getTransformedElementFrom: aType ].
	(OPUMLXMISpecsStorage primitivesMap includes: aType) ifTrue: [ ^ aType ].
	(aType isKindOf: OPUMLEnumeration) ifTrue: [ ^ self copyEnumerationType: aType ].
	isCommonType := aType package isNotNil and: [ aType package name = OPUmlCommonTypesFactory commonTypesPackageName ].
	isCommonType ifTrue: [
			self ensureCommonTypesPackage ownedTypes detect: [ :each | each name = aType name ] ifFound: [ :existingType |
					self addTransformationLinkBetween: aType and: existingType.
					^ existingType ] ].
	copiedType := aType class new
		              name: aType name;
		              visibility: aType visibility;
		              yourself.
	self addTransformationLinkBetween: aType and: copiedType.
	isCommonType
		ifTrue: [ self ensureCommonTypesPackage packagedElements add: copiedType ]
		ifFalse: [ self addTransformedElement: copiedType forOriginal: aType ].
	^ copiedType
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> targetPackageFor: anOriginalElement [

	| originalOwner |
	originalOwner := anOriginalElement owner.
	(originalOwner isNotNil and: [ self hasTransformedElementFor: originalOwner ]) ifTrue: [
		^ self getTransformedElementFrom: originalOwner ].
	^ transformedModel
]

{ #category : 'transforming' }
OntoUMLTransformationController >> transform [

	| sourceElements |
	sourceElements := OrderedCollection new.
	self collectSourceElementsFrom: originalModel into: sourceElements parentPackage: transformedModel.
	self transformEnumerationsFrom: sourceElements.
	self transformClassesFrom: sourceElements.
	self transformAssociationsFrom: sourceElements.
	self transformGeneralizationSetsFrom: sourceElements.
	isCancelled ifTrue: [ ^ nil ].
	self transformGeneralizationsFrom: sourceElements.
	^ transformedModel
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> transformAssociationsFrom: aSourceElements [

	| sortedAssociations |
	sortedAssociations := OPDependencyTopologicalSorter
		                      sort: (OntoUMLModelQuery getAssociationsFrom: aSourceElements)
		                      byDependencies: [ :eachAssociation | eachAssociation memberEnds collect: #type ]
		                      tieBreaker: [ :eachAssociation | 0 ].
	sortedAssociations do: [ :eachAssociation | OntoUMLAssociationTransformer transform: eachAssociation withController: self ]
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> transformClassesFrom: aSourceElements [

	| entities |
	entities := OntoUMLModelQuery getEntitiesFrom: aSourceElements.
	entities do: [ :entity |
			| transformedClass |
			transformedClass := OPUMLClass new name: entity name.
			self addTransformationLinkBetween: entity and: transformedClass.
			self addTransformedElement: transformedClass forOriginal: entity ].
	entities do: [ :entity | OntoUMLClassTransformer transform: entity withController: self ]
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> transformEnumerationsFrom: aSourceElements [

	aSourceElements
		select: [ :eachElement | eachElement isKindOf: OPUMLEnumeration ]
		thenDo: [ :eachEnumeration | self copyEnumerationType: eachEnumeration ]
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> transformGeneralizationSetsFrom: aSourceElements [

	| genSets |
	genSets := OntoUMLModelQuery getGeneralizationSetsFrom: aSourceElements.
	OntoUMLGeneralizationSetTransformer savedTransformation: nil.
	genSets do: [ :genSet |
			isCancelled ifTrue: [ ^ self ].
			OntoUMLGeneralizationSetTransformer transform: genSet withController: self ]
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> transformGeneralizationsFrom: aSourceElements [

	| generalizations |
	generalizations := OntoUMLModelQuery getGeneralizationsWithoutGenSetsFrom: aSourceElements.
	generalizations do: [ :generalization | OntoUMLGeneralizationTransformer transform: generalization withController: self ]
]

{ #category : 'accessing' }
OntoUMLTransformationController >> transformedElements [

	^ transformedElements
]

{ #category : 'accessing' }
OntoUMLTransformationController >> transformedModel [

	^ transformedModel
]
