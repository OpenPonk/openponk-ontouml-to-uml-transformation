"
Unit tests verifying association transformer strategy selection, self-association filtering, and delegation.
"
Class {
	#name : 'OntoUMLAssociationTransformerTest',
	#superclass : 'OntoUMLAbstractTransformationTest',
	#category : 'OpenPonk-OntoUML-Transformations-Tests-Transformers',
	#package : 'OpenPonk-OntoUML-Transformations-Tests',
	#tag : 'Transformers'
}

{ #category : 'tests' }
OntoUMLAssociationTransformerTest >> testGetTransformationReturnsSubQuantityOfAndDefault [

	| sourceClass targetClass regularAssociation subQuantityAssociation |
	sourceClass := OPUMLClass new name: 'A'.
	targetClass := OPUMLClass new name: 'B'.
	regularAssociation := self createAssociationFrom: sourceClass to: targetClass with: OntoUMLMediation new.
	subQuantityAssociation := self createAssociationFrom: sourceClass to: targetClass with: OntoUMLSubQuantityOf new.

	OntoUMLAssociationTransformer instVarNamed: #transformationIndex put: nil.
	[
		self
			assert: (OntoUMLAssociationTransformer getTransformation: subQuantityAssociation)
			identicalTo: OntoUMLTransformSubQuantityOf.
		self assert: (OntoUMLAssociationTransformer getTransformation: regularAssociation) identicalTo: OntoUMLTransformAssociation ]
		ensure: [ OntoUMLAssociationTransformer initializeTransformationIndex ]
]

{ #category : 'tests' }
OntoUMLAssociationTransformerTest >> testTransformDelegatesForDistinctEndpoints [

	| controller sourceClass targetClass transformedSource transformedTarget association result |
	controller := OntoUMLTransformationController new.
	sourceClass := OPUMLClass new name: 'Relator'.
	targetClass := OPUMLClass new name: 'Role'.
	transformedSource := OPUMLClass new name: 'Relator'.
	transformedTarget := OPUMLClass new name: 'Role'.
	controller addTransformationLinkBetween: sourceClass and: transformedSource.
	controller addTransformationLinkBetween: targetClass and: transformedTarget.
	association := self createAssociationFrom: sourceClass to: targetClass with: OntoUMLMediation new.
	association name: 'mediates'.

	result := OntoUMLAssociationTransformer transform: association withController: controller.

	self assert: result class identicalTo: OPUMLAssociation.
	self assert: result name equals: 'mediates'.
	self assertCollection: controller transformedModel packagedElements hasSameElements: { result }
]

{ #category : 'tests' }
OntoUMLAssociationTransformerTest >> testTransformSkipsAssociationWithUntransformedEndpoint [

	| controller relatorClass personClass selfAssociation dependentAssociation result |
	controller := OntoUMLTransformationController new.
	relatorClass := OPUMLClass new name: 'Relator'.
	personClass := OPUMLClass new name: 'Person'.
	controller addTransformationLinkBetween: relatorClass and: (OPUMLClass new name: 'Relator').
	controller addTransformationLinkBetween: personClass and: (OPUMLClass new name: 'Person').
	selfAssociation := self createAssociationFrom: personClass to: personClass with: OntoUMLMaterial new.
	dependentAssociation := self createAssociationFrom: relatorClass to: selfAssociation.

	result := OntoUMLAssociationTransformer transform: dependentAssociation withController: controller.

	self assert: result identicalTo: nil.
	self assertEmpty: controller transformedModel packagedElements
]

{ #category : 'tests' }
OntoUMLAssociationTransformerTest >> testTransformSkipsDerivationAssociation [

	| controller relatorClass endurantA endurantB materialAssociation derivationAssociation transformedRelator transformedEndurantA transformedEndurantB transformedMaterial result |
	controller := OntoUMLTransformationController new.
	relatorClass := OPUMLClass new name: 'Relator'.
	endurantA := OPUMLClass new name: 'EndurantA'.
	endurantB := OPUMLClass new name: 'EndurantB'.
	materialAssociation := self createAssociationFrom: endurantA to: endurantB with: OntoUMLMaterial new.
	materialAssociation name: 'material'.
	derivationAssociation := self createAssociationFrom: relatorClass to: materialAssociation with: OntoUMLDerivation new.
	derivationAssociation name: 'derivation'.

	transformedRelator := OPUMLClass new name: 'Relator'.
	transformedEndurantA := OPUMLClass new name: 'EndurantA'.
	transformedEndurantB := OPUMLClass new name: 'EndurantB'.
	transformedMaterial := self createAssociationFrom: transformedEndurantA to: transformedEndurantB.
	transformedMaterial name: 'material'.
	controller addTransformationLinkBetween: relatorClass and: transformedRelator.
	controller addTransformationLinkBetween: endurantA and: transformedEndurantA.
	controller addTransformationLinkBetween: endurantB and: transformedEndurantB.
	controller addTransformationLinkBetween: materialAssociation and: transformedMaterial.

	result := OntoUMLAssociationTransformer transform: derivationAssociation withController: controller.

	self assert: result identicalTo: nil.
	self assertEmpty: controller transformedModel packagedElements.
	self
		deny: (controller transformedElements includesKey: derivationAssociation)
		description: 'Skipped derivation association must not be registered in transformedElements'
]

{ #category : 'tests' }
OntoUMLAssociationTransformerTest >> testTransformTransformsSelfAssociation [

	| controller personClass transformedPerson selfAssociation result |
	controller := OntoUMLTransformationController new.
	personClass := OPUMLClass new name: 'Person'.
	transformedPerson := OPUMLClass new name: 'Person'.
	controller addTransformationLinkBetween: personClass and: transformedPerson.
	selfAssociation := self createAssociationFrom: personClass to: personClass with: OntoUMLMaterial new.
	selfAssociation name: 'knows'.

	result := OntoUMLAssociationTransformer transform: selfAssociation withController: controller.

	self assert: result class identicalTo: OPUMLAssociation.
	self assert: result name equals: 'knows'.
	self assert: result memberEnds first type identicalTo: transformedPerson.
	self assert: result memberEnds second type identicalTo: transformedPerson.
	self assertCollection: controller transformedModel packagedElements hasSameElements: { result }
]
