"
I check that the `Iceberg-Plugin-GitHub` package does not depend on Morphic: none of its methods refers to a class of a `Morphic-*` package (FastTable included). See issue #1913.
"
Class {
	#name : 'IceGitHubPluginDependenciesTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-Tests-Dependencies',
	#package : 'Iceberg-Tests',
	#tag : 'Dependencies'
}

{ #category : 'tests' }
IceGitHubPluginDependenciesTest >> testGitHubPluginDoesNotReferToMorphicClasses [

	| offenders |
	offenders := 'Iceberg-Plugin-GitHub' asPackage methods select: [ :method |
		             method literals anySatisfy: [ :literal |
			             literal isVariableBinding and: [ literal value isClass and: [ literal value package name beginsWith: 'Morphic' ] ] ] ].
	self assertEmpty: offenders
]
