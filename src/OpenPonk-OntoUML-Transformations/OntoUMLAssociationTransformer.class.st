"
I select and initialize the appropriate transformation strategy for OntoUML associations.
"
Class {
	#name : 'OntoUMLAssociationTransformer',
	#superclass : 'OntoUMLTransformer',
	#category : 'OpenPonk-OntoUML-Transformations-Transformers',
	#package : 'OpenPonk-OntoUML-Transformations',
	#tag : 'Transformers'
}

{ #category : 'transforming' }
OntoUMLAssociationTransformer class >> defaultTransformation [
	^ OntoUMLTransformAssociation.
]

{ #category : 'transforming' }
OntoUMLAssociationTransformer class >> getTransformation: anAssociation [

	| stereotypeClass |
	stereotypeClass := OntoUMLModelQuery getStereotypeClass: anAssociation.
	^ super getTransformation: stereotypeClass
]

{ #category : 'transforming' }
OntoUMLAssociationTransformer class >> initializeTransformationIndex [

	transformationIndex := Dictionary new.
	transformationIndex add: OntoUMLSubQuantityOf -> OntoUMLTransformSubQuantityOf.
	transformationIndex add: OntoUMLDerivation -> OntoUMLTransformDerivation
]

{ #category : 'transforming' }
OntoUMLAssociationTransformer >> transform [

	transformed memberEnds first type = transformed memberEnds second type ifTrue: [ ^ nil ].
	(transformed memberEnds allSatisfy: [ :eachEnd | controller hasTransformedElementFor: eachEnd type ]) ifFalse: [ ^ nil ].
	^ (self class getTransformation: transformed) transform: transformed withController: controller withTransformer: self
]
