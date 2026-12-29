"
I check that `IceCritiquesVisitor` reports the critiques of the changes it visits, and only of them, since the commit browser visits only the changes the user checked.

## Design Rationale

- An extension node of a diff groups the extension methods of a package on a class: each method is a node of its own, checked or not on its own. Visiting the extension node must not report the critiques of its methods, or the critiques of unchecked methods would show.
- My fixture is a real class, because the visitor asks the image for the critiques of the classes and methods it visits. Its methods belong to an extension package, and `tearDown` removes both packages.
"
Class {
	#name : 'IceCritiquesVisitorTest',
	#superclass : 'TestCase',
	#instVars : [
		'extendedClass'
	],
	#category : 'Iceberg-Tests-Changes',
	#package : 'Iceberg-Tests',
	#tag : 'Changes'
}

{ #category : 'accessing' }
IceCritiquesVisitorTest >> additionOfMethodNamed: aSelector [

	^ IceAddition definition: (IceMethodDefinition
		   className: extendedClass name
		   classIsMeta: false
		   protocol: self extensionProtocol
		   name: aSelector
		   sourceCode: (extendedClass >> aSelector) sourceCode)
]

{ #category : 'accessing' }
IceCritiquesVisitorTest >> extendedPackageName [

	^ 'IcebergMockCritiquesExtendedPackage'
]

{ #category : 'accessing' }
IceCritiquesVisitorTest >> extendingPackageName [

	^ 'IcebergMockCritiquesExtendingPackage'
]

{ #category : 'accessing' }
IceCritiquesVisitorTest >> extensionProtocol [

	^ '*' , self extendingPackageName
]

{ #category : 'running' }
IceCritiquesVisitorTest >> setUp [

	super setUp.
	extendedClass := self class classInstaller make: [ :builder |
		                 builder
			                 name: #IcebergMockCritiquesExtendedClass;
			                 package: self extendedPackageName ].
	#( checkedMethod uncheckedMethod ) do: [ :selector | extendedClass compile: selector , ' ^ self isNil ifTrue: [ 1 ] ifFalse: [ 2 ]' classified: self extensionProtocol ]
]

{ #category : 'running' }
IceCritiquesVisitorTest >> tearDown [

	{
		self extendingPackageName.
		self extendedPackageName } do: [ :packageName | self packageOrganizer removePackage: packageName ].
	super tearDown
]

{ #category : 'tests' }
IceCritiquesVisitorTest >> testVisitingAnExtensionReportsOnlyTheCritiquesOfTheMethodsVisited [

	| visitor |
	visitor := IceCritiquesVisitor new.

	(IceAddition definition: (IceExtensionDefinition named: extendedClass name isMeta: false packageName: self extendingPackageName)) accept: visitor.
	(self additionOfMethodNamed: #checkedMethod) accept: visitor.

	self assert: (visitor critiques collect: [ :critique | critique entity selector ] as: Set) equals: #( checkedMethod ) asSet
]
