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
		             method ast allChildren anySatisfy: [ :node |
			             node isVariable and: [
				             node isGlobalVariable and: [
					             node binding value isClass and: [ node binding value package name beginsWith: 'Morphic' ] ] ] ] ].
	self assertEmpty: offenders
]
