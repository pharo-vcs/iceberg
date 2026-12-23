"
I test how Iceberg handles scoped extensions: importing them, comparing two versions of a package, and applying the difference, as a commit does.

A scoped extension has a definition of its own, as a class does. A legacy extension only has methods.

I work on snapshots in memory: I need no repository and I load nothing in the image.
"
Class {
	#name : 'IceScopedExtensionTest',
	#superclass : 'TestCase',
	#category : 'Iceberg-Tests-Changes',
	#package : 'Iceberg-Tests',
	#tag : 'Changes'
}

{ #category : 'helpers' }
IceScopedExtensionTest >> commitChangesFrom: oldSnapshot to: newSnapshot [
	"Answer the snapshot a commit writes: the old one with the changes applied"

	| patcher |
	patcher := MCPatcher snapshot: oldSnapshot.
	(self diffFrom: oldSnapshot to: newSnapshot) / 'Definer' accept: (IceMCSnapshotPatchVisitor new
			 patcher: patcher;
			 yourself).
	^ patcher patchedSnapshot
]

{ #category : 'helpers' }
IceScopedExtensionTest >> diffFrom: oldSnapshot to: newSnapshot [

	^ IceDiff new diff: (self treeOf: newSnapshot) with: (self treeOf: oldSnapshot)
]

{ #category : 'helpers' }
IceScopedExtensionTest >> emptyPackage [

	^ MCSnapshot fromDefinitions: { (MCOrganizationDefinition packageName: #Definer) }
]

{ #category : 'helpers' }
IceScopedExtensionTest >> packageExtending: aClassName [
	"A package with one scoped extension, which has one method"

	^ MCSnapshot fromDefinitions: {
			  (MCOrganizationDefinition packageName: #Definer).
			  ((MCExtensionDefinition named: #MyExtension)
				   extendedClassName: aClassName;
				   packageName: #Definer;
				   yourself).
			  (MCMethodDefinition
				   className: #MyExtension
				   classIsMeta: false
				   selector: #foo
				   category: #accessing
				   timeStamp: ''
				   source: 'foo ^ 42') }
]

{ #category : 'tests' }
IceScopedExtensionTest >> testCommitAChangeOfTheExtendedClass [

	| committed |
	committed := self commitChangesFrom: (self packageExtending: #Object) to: (self packageExtending: #String).

	self assert: (committed definitions detect: #isClassDefinition) extendedClassName equals: #String.
	self assert: committed definitions size equals: 3
]

{ #category : 'tests' }
IceScopedExtensionTest >> testCommitANewScopedExtension [

	| new committed |
	new := self packageExtending: #Object.

	committed := self commitChangesFrom: self emptyPackage to: new.

	self assertCollection: committed definitions hasSameElements: new definitions
]

{ #category : 'tests' }
IceScopedExtensionTest >> testCommitTheRemovalOfAScopedExtension [

	| committed |
	committed := self commitChangesFrom: (self packageExtending: #Object) to: self emptyPackage.

	self assertCollection: committed definitions hasSameElements: self emptyPackage definitions
]

{ #category : 'tests' }
IceScopedExtensionTest >> testImportAScopedExtension [

	| node |
	node := (self treeOf: (self packageExtending: #Object)) / 'Definer' / 'MyExtension'.

	self assert: (node value contents includesSubstring: 'extendedClass: #Object').
	self assert: (node / 'foo') value isMethodDefinition
]

{ #category : 'helpers' }
IceScopedExtensionTest >> treeOf: aSnapshot [

	| tree packageNode |
	tree := IceNode value: IceRootDefinition new.
	packageNode := tree addChild: (IcePackageDefinition named: #Definer).
	aSnapshot definitions do: [ :definition |
			definition accept: (IceMCDefinitionImporter new
					 packageNode: packageNode;
					 snapshot: aSnapshot;
					 yourself) ].
	^ tree
]
