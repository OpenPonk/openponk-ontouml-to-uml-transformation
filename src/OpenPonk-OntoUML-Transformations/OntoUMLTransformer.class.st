"
I am the abstract base class responsible for selecting and initializing the appropriate transformation strategy (an OntoUMLTransformation) for a given OntoUML element.
"
Class {
	#name : 'OntoUMLTransformer',
	#superclass : 'Object',
	#instVars : [
		'transformed',
		'controller'
	],
	#classInstVars : [
		'transformationIndex'
	],
	#category : 'OpenPonk-OntoUML-Transformations-Transformers',
	#package : 'OpenPonk-OntoUML-Transformations',
	#tag : 'Transformers'
}

{ #category : 'transforming' }
OntoUMLTransformer class >> defaultTransformation [
	^ self subclassResponsibility.
]

{ #category : 'transforming' }
OntoUMLTransformer class >> getTransformation: anObject [

	transformationIndex ifNil: [ self initializeTransformationIndex ].
	^ transformationIndex at: (self transformationKeyFor: anObject) ifAbsent: [ self defaultTransformation ]
]

{ #category : 'transforming' }
OntoUMLTransformer class >> initializeTransformationIndex [
	^self subclassResponsibility.
]

{ #category : 'transforming' }
OntoUMLTransformer class >> transform: aTransformed withController: aController [
 	| instance |
	instance := self new.
	instance transformed: aTransformed;
		controller: aController.
	^ instance transform.
]

{ #category : 'transforming' }
OntoUMLTransformer class >> transformationKeyFor: anObject [

	^ OntoUMLModelQuery getStereotypeClass: anObject
]

{ #category : 'accessing' }
OntoUMLTransformer >> controller [
	^ controller
]

{ #category : 'accessing' }
OntoUMLTransformer >> controller: anObject [

	controller := anObject
]

{ #category : 'transforming' }
OntoUMLTransformer >> transform [ 
	^ self subclassResponsibility.
]

{ #category : 'accessing' }
OntoUMLTransformer >> transformed [

	^ transformed
]

{ #category : 'accessing' }
OntoUMLTransformer >> transformed: anObject [

	transformed := anObject
]
