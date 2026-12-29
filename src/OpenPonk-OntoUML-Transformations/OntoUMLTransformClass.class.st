"
I execute the transformation of an OntoUML stereotyped class into a standard UML class, mapping attributes, operations, and property constraints.
"
Class {
	#name : 'OntoUMLTransformClass',
	#superclass : 'OntoUMLTransformation',
	#category : 'OpenPonk-OntoUML-Transformations-Transformations',
	#package : 'OpenPonk-OntoUML-Transformations',
	#tag : 'Transformations'
}

{ #category : 'transforming' }
OntoUMLTransformClass >> createClassFor: aEntity [

	| createdClass |
	createdClass := (controller hasTransformedElementFor: aEntity)
		                ifTrue: [ controller getTransformedElementFrom: aEntity ]
		                ifFalse: [ OPUMLClass new ].
	createdClass
		name: aEntity name;
		isAbstract: aEntity isAbstract.
	self copyCommentsFrom: aEntity to: createdClass.
	createdClass ownedAttributes: (self copyAttributes: aEntity ownedAttributes for: createdClass).
	createdClass ownedOperations: (self copyOperations: aEntity ownedOperations for: createdClass).
	^ createdClass
]

{ #category : 'transforming' }
OntoUMLTransformClass >> transform [

	| entityClass alreadyRegistered |
	alreadyRegistered := controller hasTransformedElementFor: transformed.
	entityClass := self createClassFor: transformed.
	alreadyRegistered ifFalse: [
			controller addTransformationLinkBetween: transformed and: entityClass.
			controller addTransformedElement: entityClass forOriginal: transformed ].
	^ entityClass
]
