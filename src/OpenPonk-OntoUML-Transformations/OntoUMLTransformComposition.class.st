"
I execute the transformation of specific OntoUML meronymic associations into standard UML composite aggregations, configuring appropriate navigability and aggregation properties.
"
Class {
	#name : 'OntoUMLTransformComposition',
	#superclass : 'OntoUMLTransformation',
	#category : 'OpenPonk-OntoUML-Transformations-Transformations',
	#package : 'OpenPonk-OntoUML-Transformations',
	#tag : 'Transformations'
}

{ #category : 'transforming' }
OntoUMLTransformComposition >> createComposition [

	| composition transformedGeneral transformedSpecific |
	composition := OPUMLAssociation new.
	composition name: transformer name.
	transformedGeneral := controller getTransformedElementFrom: transformed general.
	transformedSpecific := controller getTransformedElementFrom: transformed specific.
	composition memberEnds add: (self
			 createCompositionEndFor: composition
			 withEndType: transformedGeneral
			 withOpposingEnd: transformedSpecific
			 navigable: false).
	composition memberEnds add: (self
			 createCompositionEndFor: composition
			 withEndType: transformedSpecific
			 withOpposingEnd: transformedGeneral
			 navigable: true).
	self validateAssociation: composition.
	^ composition
]

{ #category : 'transforming' }
OntoUMLTransformComposition >> transform [

	| composition |
	composition := self createComposition.
	controller addTransformedElement: composition forOriginal: transformed specific.
	^ composition
]
