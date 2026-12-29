"
Unit tests verifying transformation of OntoUML classes into plain UML classes, including attributes, operations, multiplicities, and comments.
"
Class {
	#name : 'OntoUMLTransformClassTest',
	#superclass : 'OntoUMLAbstractTransformationTest',
	#category : 'OpenPonk-OntoUML-Transformations-Tests-Transformations',
	#package : 'OpenPonk-OntoUML-Transformations-Tests',
	#tag : 'Transformations'
}

{ #category : 'tests' }
OntoUMLTransformClassTest >> testResolveTransformedTypeCopiesExternalEnumerationNotInSourcePackage [

	| sourcePackage externalEnum personClass statusAttr resultModel transformedPerson transformedStatus |
	sourcePackage := OPUMLPackage new name: 'ExternalEnumModel'.
	externalEnum := OPUMLEnumeration new
		                name: 'ExternalStatus';
		                yourself.
	externalEnum ownedLiterals add: (OPUMLEnumerationLiteral new
			 name: 'Pending';
			 yourself).
	personClass := OPUMLClass new
		               name: 'Person';
		               applyStereotype: OntoUMLKind new;
		               yourself.
	statusAttr := OPUMLProperty new
		              name: 'status';
		              type: externalEnum;
		              yourself.
	personClass ownedAttributes add: statusAttr.
	sourcePackage packagedElements add: personClass.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.
	transformedPerson := resultModel packagedElements detect: [ :each | (each isKindOf: OPUMLClass) and: [ each name = 'Person' ] ].
	transformedStatus := (transformedPerson ownedAttributes detect: [ :each | each name = 'status' ]) type.
	self assert: transformedStatus class identicalTo: OPUMLEnumeration.
	self deny: transformedStatus identicalTo: externalEnum.
	self assert: transformedStatus name equals: 'ExternalStatus'.
	self assertCollection: (transformedStatus ownedLiterals collect: #name) hasSameElements: #( 'Pending' ).
	self assertCollection: resultModel packagedElements includesAll: { transformedStatus }
]

{ #category : 'tests' }
OntoUMLTransformClassTest >> testTransformCopiesClassAttributesCommentsAndSkipsAssociationEnds [

	| controller sourceClass sourceComment attributeProperty attributeComment lowerBound upperBound associationEnd resultClass copiedProperty |
	controller := OntoUMLTransformationController new.
	sourceClass := OPUMLClass new name: 'Customer'.
	sourceComment := OPUMLComment new body: 'Class note'.
	sourceClass ownedComments: { sourceComment }.

	lowerBound := OPUMLLiteralInteger new value: 0.
	upperBound := OPUMLLiteralUnlimitedNatural new value: 1.
	attributeComment := OPUMLComment new body: 'Attr note'.
	attributeProperty := OPUMLProperty new
		                     name: 'code';
		                     isStatic: true;
		                     isReadOnly: true;
		                     isDerived: true;
		                     isOrdered: true;
		                     isUnique: false;
		                     visibility: OPUMLVisibilityKind private;
		                     lowerValue: lowerBound;
		                     upperValue: upperBound;
		                     owningClass: sourceClass;
		                     yourself.
	attributeProperty ownedComments: { attributeComment }.

	associationEnd := OPUMLProperty new
		                  name: 'navEnd';
		                  owningClass: sourceClass;
		                  association: OPUMLAssociation new;
		                  yourself.

	resultClass := OntoUMLTransformClass
		               transform: sourceClass
		               withController: controller
		               withTransformer: OntoUMLClassTransformer new.

	self assert: resultClass class identicalTo: OPUMLClass.
	self deny: resultClass identicalTo: sourceClass.
	self assert: resultClass name equals: 'Customer'.
	self assert: (controller getTransformedElementFrom: sourceClass) identicalTo: resultClass.
	self assertCollection: controller transformedModel packagedElements hasSameElements: { resultClass }.
	self assert: resultClass ownedComments size equals: 1.
	self assert: resultClass ownedComments first body equals: 'Class note'.
	self deny: resultClass ownedComments first identicalTo: sourceComment.

	self assert: resultClass ownedAttributes size equals: 1.
	copiedProperty := resultClass ownedAttributes first.
	self deny: copiedProperty identicalTo: attributeProperty.
	self assert: copiedProperty name equals: 'code'.
	self assert: copiedProperty owningClass identicalTo: resultClass.
	self assert: copiedProperty isStatic description: 'Transformed attribute must preserve isStatic'.
	self assert: copiedProperty isReadOnly description: 'Transformed attribute must preserve isReadOnly'.
	self assert: copiedProperty isDerived description: 'Transformed attribute must preserve isDerived'.
	self assert: copiedProperty isOrdered description: 'Transformed attribute must preserve isOrdered'.
	self deny: copiedProperty isUnique description: 'Transformed attribute must preserve isUnique = false'.
	self assert: copiedProperty visibility equals: OPUMLVisibilityKind private.
	self assert: copiedProperty lowerValue value equals: 0.
	self assert: copiedProperty upperValue value equals: 1.
	self deny: copiedProperty lowerValue identicalTo: lowerBound.
	self deny: copiedProperty upperValue identicalTo: upperBound.
	self assert: copiedProperty ownedComments size equals: 1.
	self assert: copiedProperty ownedComments first body equals: 'Attr note'.
	self deny: copiedProperty ownedComments first identicalTo: attributeComment
]

{ #category : 'tests' }
OntoUMLTransformClassTest >> testTransformCopiesOperations [

	| controller sourceClass sourceOperation sourceComment resultClass copiedOperation validationWarnings |
	controller := OntoUMLTransformationController new.
	sourceClass := OPUMLClass new name: 'Person'.
	sourceOperation := OPUMLOperation new
		                   name: 'compute';
		                   isAbstract: true;
		                   isStatic: true;
		                   visibility: OPUMLVisibilityKind protected;
		                   owningClass: sourceClass;
		                   yourself.
	sourceComment := OPUMLComment new
		                 body: 'Operation comment';
		                 yourself.
	sourceOperation ownedComments: { sourceComment }.

	resultClass := OntoUMLTransformClass
		               transform: sourceClass
		               withController: controller
		               withTransformer: OntoUMLClassTransformer new.

	self assert: resultClass ownedOperations size equals: 1.
	copiedOperation := resultClass ownedOperations first.
	self deny: copiedOperation identicalTo: sourceOperation.
	self assert: copiedOperation name equals: 'compute'.
	self assert: copiedOperation owningClass identicalTo: resultClass.
	self assert: copiedOperation isAbstract description: 'Transformed operation must preserve isAbstract'.
	self assert: copiedOperation isStatic description: 'Transformed operation must preserve isStatic'.
	self assert: copiedOperation visibility equals: OPUMLVisibilityKind protected.
	self assert: copiedOperation ownedComments size equals: 1.
	self assert: copiedOperation ownedComments first body equals: 'Operation comment'.
	self deny: copiedOperation ownedComments first identicalTo: sourceComment.

	validationWarnings := OrderedCollection new.
	[ (OPUmlOperationViewModel new model: copiedOperation) validate ]
		on: OPModelInvalid
		do: [ :warning |
				validationWarnings add: warning messageText.
				warning resume ].
	self assertEmpty: validationWarnings
]

{ #category : 'tests' }
OntoUMLTransformClassTest >> testTransformCustomCommonTypeProducesSystemCommonTypesPackageWithoutDuplicatingCanonicalTypes [

	| sourcePackage commonTypes currencyType dateType accountClass currencyAttr dateAttr resultModel transformedCommonTypes transformedAccount transformedCurrencyAttr transformedDateAttr |
	sourcePackage := OPUMLPackage new name: 'CustomCommonTypeModel'.
	commonTypes := OPUmlCommonTypesFactory new commonTypesPackage.
	currencyType := OPUMLDataType new
		                name: 'Currency';
		                yourself.
	commonTypes packagedElements add: currencyType.
	accountClass := OPUMLClass new
		                name: 'Account';
		                applyStereotype: OntoUMLKind new;
		                yourself.
	currencyAttr := OPUMLProperty new
		                name: 'currency';
		                type: currencyType;
		                yourself.
	accountClass ownedAttributes add: currencyAttr.
	sourcePackage packagedElements addAll: {
			commonTypes.
			accountClass }.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.
	transformedCommonTypes := resultModel nestedPackages detect: [ :each |
		                          each name = OPUmlCommonTypesFactory commonTypesPackageName ].
	self
		assert: (OPUmlPackageViewModel new model: transformedCommonTypes) isSystemElement
		description: 'Transformed CommonTypes with only custom types used must remain a hidden system package'.
	self assert: (transformedCommonTypes packagedElements count: [ :each | each name = 'Currency' ]) equals: 1.
	transformedAccount := resultModel packagedElements detect: [ :each | (each isKindOf: OPUMLClass) and: [ each name = 'Account' ] ].
	transformedCurrencyAttr := transformedAccount ownedAttributes detect: [ :each | each name = 'currency' ].
	self assert: transformedCurrencyAttr type package identicalTo: transformedCommonTypes.

	dateType := commonTypes packagedElements detect: [ :each | each name = 'Date' ].
	dateAttr := OPUMLProperty new
		            name: 'openedOn';
		            type: dateType;
		            yourself.
	accountClass ownedAttributes add: dateAttr.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.
	transformedCommonTypes := resultModel nestedPackages detect: [ :each |
		                          each name = OPUmlCommonTypesFactory commonTypesPackageName ].
	self
		assert: (OPUmlPackageViewModel new model: transformedCommonTypes) isSystemElement
		description: 'Transformed CommonTypes with canonical and custom types must remain a hidden system package'.
	self assert: (transformedCommonTypes packagedElements count: [ :each | each name = 'Date' ]) equals: 1.
	self assert: (transformedCommonTypes packagedElements count: [ :each | each name = 'Currency' ]) equals: 1.
	transformedAccount := resultModel packagedElements detect: [ :each | (each isKindOf: OPUMLClass) and: [ each name = 'Account' ] ].
	transformedDateAttr := transformedAccount ownedAttributes detect: [ :each | each name = 'openedOn' ].
	self
		assert: transformedDateAttr type
		identicalTo: (transformedCommonTypes packagedElements detect: [ :each | each name = 'Date' ])
]

{ #category : 'tests' }
OntoUMLTransformClassTest >> testTransformHandlesNilAttributeMultiplicities [

	| controller sourceClass attributeProperty resultClass copiedProperty |
	controller := OntoUMLTransformationController new.
	sourceClass := OPUMLClass new name: 'Item'.
	attributeProperty := OPUMLProperty new
		                     name: 'label';
		                     owningClass: sourceClass;
		                     yourself.

	resultClass := OntoUMLTransformClass
		               transform: sourceClass
		               withController: controller
		               withTransformer: OntoUMLClassTransformer new.

	self assert: resultClass ownedAttributes size equals: 1.
	copiedProperty := resultClass ownedAttributes first.
	self assert: copiedProperty lowerValue identicalTo: nil.
	self assert: copiedProperty upperValue identicalTo: nil
]

{ #category : 'tests' }
OntoUMLTransformClassTest >> testTransformPreservesIsAbstractAttributeTypesDefaultsAndOperationParameters [

	| sourcePackage commonTypes dateType dateTimeType customDataType statusEnum activeLiteral inactiveLiteral personClass addressClass ageAttr birthAttr updatedAttr customAttr statusAttr addressAttr nullDefaultAttr renameOp nameParam returnParam resultModel transformedPerson transformedAddress transformedAge transformedBirth transformedUpdated transformedCustom transformedStatus transformedAddressAttr transformedNullAttr transformedOp copiedNameParam copiedReturnParam xmiString reloadedPackage reloadedPerson |
	sourcePackage := OPUMLPackage new name: 'OntoModel'.
	commonTypes := OPUmlCommonTypesFactory new commonTypesPackage.
	dateType := commonTypes packagedElements detect: [ :each | each name = 'Date' ].
	dateTimeType := commonTypes packagedElements detect: [ :each | each name = 'DateTime' ].
	customDataType := OPUMLDataType new
		                  name: 'Money';
		                  visibility: OPUMLVisibilityKind public;
		                  yourself.
	statusEnum := OPUMLEnumeration new
		              name: 'Status';
		              visibility: OPUMLVisibilityKind public;
		              yourself.
	activeLiteral := OPUMLEnumerationLiteral new name: 'Active'.
	inactiveLiteral := OPUMLEnumerationLiteral new name: 'Inactive'.
	statusEnum ownedLiterals
		add: activeLiteral;
		add: inactiveLiteral.

	personClass := OPUMLClass new
		               name: 'Person';
		               isAbstract: true;
		               applyStereotype: OntoUMLCategory new;
		               yourself.
	addressClass := OPUMLClass new
		                name: 'Address';
		                isAbstract: false;
		                applyStereotype: OntoUMLKind new;
		                yourself.

	ageAttr := OPUMLProperty new
		           name: 'age';
		           type: (OPUMLXMISpecsStorage primitiveTypeNamed: 'Integer');
		           defaultValue: (OPUMLOpaqueExpression new
				            bodies: { '0' };
				            languages: { 'OCL' };
				            yourself);
		           yourself.
	birthAttr := OPUMLProperty new
		             name: 'birthDate';
		             type: dateType;
		             defaultValue: (OPUMLLiteralString new value: '2000-01-01');
		             yourself.
	updatedAttr := OPUMLProperty new
		               name: 'updatedAt';
		               type: dateTimeType;
		               yourself.
	customAttr := OPUMLProperty new
		              name: 'balance';
		              type: customDataType;
		              yourself.
	statusAttr := OPUMLProperty new
		              name: 'status';
		              type: statusEnum;
		              yourself.
	addressAttr := OPUMLProperty new
		               name: 'homeAddress';
		               type: addressClass;
		               yourself.
	nullDefaultAttr := OPUMLProperty new
		                   name: 'nickname';
		                   defaultValue: OPUMLLiteralNull new;
		                   yourself.
	personClass ownedAttributes addAll: {
			ageAttr.
			birthAttr.
			updatedAttr.
			customAttr.
			statusAttr.
			addressAttr.
			nullDefaultAttr }.

	nameParam := OPUMLParameter new
		             name: 'newName';
		             direction: OPUMLParameterDirectionKind in;
		             type: (OPUMLXMISpecsStorage primitiveTypeNamed: 'String');
		             lowerValue: (OPUMLLiteralInteger new value: 1);
		             upperValue: (OPUMLLiteralUnlimitedNatural new value: 1);
		             defaultValue: (OPUMLLiteralString new value: 'anon');
		             isOrdered: true;
		             isUnique: false;
		             ownedComments: { (OPUMLComment new body: 'Input name') };
		             yourself.
	returnParam := OPUMLParameter new
		               name: 'result';
		               direction: OPUMLParameterDirectionKind return;
		               type: addressClass;
		               yourself.
	renameOp := OPUMLOperation new
		            name: 'relocate';
		            ownedParameters: {
				            nameParam.
				            returnParam };
		            yourself.
	personClass ownedOperations add: renameOp.

	sourcePackage packagedElements addAll: {
			commonTypes.
			customDataType.
			statusEnum.
			personClass.
			addressClass }.

	resultModel := OntoUMLTransformationController transformModel: sourcePackage.
	transformedPerson := resultModel packagedElements detect: [ :each | (each isKindOf: OPUMLClass) and: [ each name = 'Person' ] ].
	transformedAddress := resultModel packagedElements detect: [ :each | (each isKindOf: OPUMLClass) and: [ each name = 'Address' ] ].

	self assert: transformedPerson isAbstract description: 'Transformed class must preserve isAbstract = true'.
	self deny: transformedAddress isAbstract description: 'Transformed class must preserve isAbstract = false'.

	transformedAge := transformedPerson ownedAttributes detect: [ :each | each name = 'age' ].
	self assert: transformedAge type identicalTo: (OPUMLXMISpecsStorage primitiveTypeNamed: 'Integer').
	self assert: transformedAge defaultValue class identicalTo: OPUMLOpaqueExpression.
	self deny: transformedAge defaultValue identicalTo: ageAttr defaultValue.
	self assert: transformedAge defaultValue bodies asArray equals: #( '0' ).
	self assert: transformedAge defaultValue languages asArray equals: #( 'OCL' ).

	transformedBirth := transformedPerson ownedAttributes detect: [ :each | each name = 'birthDate' ].
	transformedUpdated := transformedPerson ownedAttributes detect: [ :each | each name = 'updatedAt' ].
	self assert: transformedBirth type class identicalTo: OPUMLDataType.
	self assert: transformedBirth type name equals: 'Date'.
	self deny: transformedBirth type identicalTo: dateType.
	self assert: transformedBirth type package name equals: OPUmlCommonTypesFactory commonTypesPackageName.
	self assert: transformedUpdated type package identicalTo: transformedBirth type package.
	self assert: resultModel nestedPackages size equals: 1.
	self assert: transformedBirth defaultValue class identicalTo: OPUMLLiteralString.
	self assert: transformedBirth defaultValue value equals: '2000-01-01'.

	transformedCustom := transformedPerson ownedAttributes detect: [ :each | each name = 'balance' ].
	self assert: transformedCustom type class identicalTo: OPUMLDataType.
	self assert: transformedCustom type name equals: 'Money'.
	self deny: transformedCustom type identicalTo: customDataType.

	transformedStatus := transformedPerson ownedAttributes detect: [ :each | each name = 'status' ].
	self assert: transformedStatus type class identicalTo: OPUMLEnumeration.
	self assert: transformedStatus type name equals: 'Status'.
	self deny: transformedStatus type identicalTo: statusEnum.
	self assertCollection: (transformedStatus type ownedLiterals collect: #name) hasSameElements: #( 'Active' 'Inactive' ).

	transformedAddressAttr := transformedPerson ownedAttributes detect: [ :each | each name = 'homeAddress' ].
	self assert: transformedAddressAttr type identicalTo: transformedAddress.

	transformedNullAttr := transformedPerson ownedAttributes detect: [ :each | each name = 'nickname' ].
	self assert: transformedNullAttr defaultValue class identicalTo: OPUMLLiteralNull.
	self deny: transformedNullAttr defaultValue identicalTo: nullDefaultAttr defaultValue.

	transformedOp := transformedPerson ownedOperations first.
	self assert: transformedOp ownedParameters size equals: 2.
	copiedNameParam := transformedOp ownedParameters first.
	self deny: copiedNameParam identicalTo: nameParam.
	self assert: copiedNameParam name equals: 'newName'.
	self assert: copiedNameParam direction equals: OPUMLParameterDirectionKind in.
	self assert: copiedNameParam type identicalTo: (OPUMLXMISpecsStorage primitiveTypeNamed: 'String').
	self assert: copiedNameParam lower equals: 1.
	self assert: copiedNameParam upper equals: 1.
	self assert: copiedNameParam defaultValue value equals: 'anon'.
	self assert: copiedNameParam isOrdered description: 'Parameter isOrdered must be preserved'.
	self deny: copiedNameParam isUnique description: 'Parameter isUnique must be preserved'.
	self assert: copiedNameParam ownedComments first body equals: 'Input name'.
	copiedReturnParam := transformedOp ownedParameters second.
	self assert: copiedReturnParam direction equals: OPUMLParameterDirectionKind return.
	self assert: copiedReturnParam type identicalTo: transformedAddress.

	xmiString := OPUMLXMIWriter toString: resultModel.
	reloadedPackage := OPUMLXMIReader readFrom: xmiString readStream.
	reloadedPerson := reloadedPackage packagedElements detect: [ :each | (each isKindOf: OPUMLClass) and: [ each name = 'Person' ] ].
	self assert: reloadedPerson isAbstract description: 'Reloaded class must preserve isAbstract'.
	self assert: (reloadedPerson ownedAttributes detect: [ :each | each name = 'birthDate' ]) type name equals: 'Date'.
	self assert: (reloadedPerson ownedAttributes detect: [ :each | each name = 'updatedAt' ]) type name equals: 'DateTime'.
	self assert: (reloadedPerson ownedAttributes detect: [ :each | each name = 'homeAddress' ]) type name equals: 'Address'.
	self assert: reloadedPerson ownedOperations first ownedParameters second type name equals: 'Address'
]
