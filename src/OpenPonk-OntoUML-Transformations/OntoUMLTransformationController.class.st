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

{ #category : 'actions' }
OntoUMLTransformationController >> cancel [

	isCancelled := true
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
		                     yourself.
	self addTransformationLinkBetween: anEnumeration and: copiedEnumeration.
	self addElementToTransformedModel: copiedEnumeration.
	^ copiedEnumeration
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> ensureCommonTypesPackage [

	^ transformedModel nestedPackages detect: [ :each | each name = OPUmlCommonTypesFactory commonTypesPackageName ] ifNone: [
			  | createdPackage |
			  createdPackage := OPUMLPackage new name: OPUmlCommonTypesFactory commonTypesPackageName.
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

	| copiedType |
	aType ifNil: [ ^ nil ].
	(self hasTransformedElementFor: aType) ifTrue: [ ^ self getTransformedElementFrom: aType ].
	(OPUMLXMISpecsStorage primitivesMap includes: aType) ifTrue: [ ^ aType ].
	(aType isKindOf: OPUMLEnumeration) ifTrue: [ ^ self copyEnumerationType: aType ].
	copiedType := aType class new
		              name: aType name;
		              visibility: aType visibility;
		              yourself.
	self addTransformationLinkBetween: aType and: copiedType.
	(aType package isNotNil and: [ aType package name = OPUmlCommonTypesFactory commonTypesPackageName ])
		ifTrue: [ self ensureCommonTypesPackage packagedElements add: copiedType ]
		ifFalse: [ self addElementToTransformedModel: copiedType ].
	^ copiedType
]

{ #category : 'transforming' }
OntoUMLTransformationController >> transform [

	self transformClasses.
	self transformAssociations.
	self transformGeneralizationSets.
	isCancelled ifTrue: [ ^ nil ].
	self transformGeneralizations.
	^ transformedModel
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> transformAssociations [

	| sortedAssociations |
	sortedAssociations := OPDependencyTopologicalSorter
		                      sort: (OntoUMLModelQuery getAssociationsFrom: originalModel)
		                      byDependencies: [ :eachAssociation | eachAssociation memberEnds collect: #type ]
		                      tieBreaker: [ :eachAssociation | 0 ].
	sortedAssociations do: [ :eachAssociation | OntoUMLAssociationTransformer transform: eachAssociation withController: self ]
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> transformClasses [

	| entities |
	entities := OntoUMLModelQuery getEntitiesFrom: originalModel.
	entities do: [ :entity |
			| transformedClass |
			transformedClass := OPUMLClass new name: entity name.
			self addTransformationLinkBetween: entity and: transformedClass.
			self addElementToTransformedModel: transformedClass ].
	entities do: [ :entity | OntoUMLClassTransformer transform: entity withController: self ]
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> transformGeneralizationSets [

	| genSets |
	genSets := OntoUMLModelQuery getGeneralizationSetsFrom: originalModel.
	OntoUMLGeneralizationSetTransformer savedTransformation: nil.
	genSets do: [ :genSet |
			isCancelled ifTrue: [ ^ self ].
			OntoUMLGeneralizationSetTransformer transform: genSet withController: self ]
]

{ #category : 'private - transforming' }
OntoUMLTransformationController >> transformGeneralizations [

	| generalizations |
	generalizations := OntoUMLModelQuery getGeneralizationsWithoutGenSetsFrom: originalModel.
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
