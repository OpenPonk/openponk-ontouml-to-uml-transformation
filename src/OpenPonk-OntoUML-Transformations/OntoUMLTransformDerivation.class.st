"
Handles OntoUML derivation associations during OntoUML-to-UML transformation by omitting them from the generated plain UML model. Derivation is an ontological traceability relation between a relator and its derived material association, both of which are already transformed into plain UML elements.
"
Class {
	#name : 'OntoUMLTransformDerivation',
	#superclass : 'OntoUMLTransformation',
	#category : 'OpenPonk-OntoUML-Transformations-Transformations',
	#package : 'OpenPonk-OntoUML-Transformations',
	#tag : 'Transformations'
}

{ #category : 'transforming' }
OntoUMLTransformDerivation >> transform [

	^ nil
]
