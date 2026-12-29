"
I visit the definitions of a commit and add the dependency of each of them to an `IceCherrypicker`, so cherry-picking a change also brings the definitions it needs.

`IceDefinedDependency>>#addTransitiveDependenciesFrom:to:` and `IceMethodDependency>>#addTransitiveDependenciesFrom:to:` create me.

## Variables

### Instance variables

- **cherrypicker** (`IceCherrypicker`): the cherry-picker that collects the dependencies I find.
"
Class {
	#name : 'IceAsDependencyVisitor',
	#superclass : 'Object',
	#instVars : [
		'cherrypicker'
	],
	#category : 'Iceberg-Cherrypicking',
	#package : 'Iceberg',
	#tag : 'Cherrypicking'
}

{ #category : 'accessing' }
IceAsDependencyVisitor >> cherrypicker: anIceCherrypicker [ 
	cherrypicker := anIceCherrypicker
]

{ #category : 'visiting' }
IceAsDependencyVisitor >> visitClassDefinition: anIceClassDefinition [
	^ IceClassDependency new
		definition: anIceClassDefinition;
		cherrypicker: cherrypicker ;
		yourself
]

{ #category : 'visiting' }
IceAsDependencyVisitor >> visitExtensionDefinition: anIceExtensionDefinition [
	^ IceExtendedClassDependency new
		definition: anIceExtensionDefinition;
		cherrypicker: cherrypicker;
		yourself
]

{ #category : 'visiting' }
IceAsDependencyVisitor >> visitMethodNode: anIceMethodDefinition [ 
	^ IceMethodDependency new
	definition: anIceMethodDefinition ;
	cherrypicker: cherrypicker ;
	yourself 
]

{ #category : 'visiting' }
IceAsDependencyVisitor >> visitPackage: anIcePackageDefinition [
	^ IcePackageDependency new
		definition: anIcePackageDefinition;
		cherrypicker: cherrypicker;
		yourself
]

{ #category : 'visiting' }
IceAsDependencyVisitor >> visitTraitDefinition: anIceTraitDefinition [
	^ IceTraitDependency new
		definition: anIceTraitDefinition;
		cherrypicker: cherrypicker;
		yourself
]

{ #category : 'visiting' }
IceAsDependencyVisitor >> visitTreeNode: anIceNode [
	^ anIceNode value definition accept: self
]
