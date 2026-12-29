"
I am a class that listens to system events and dispatch them to the right iceberg object.
I'm mainly used to mark as dirty packages whose methods and classes are modified.

I'm implemented as class side methods to avoid memory leaks and problems when unsubscribing to events.
"
Class {
	#name : 'IceSystemEventListener',
	#superclass : 'Object',
	#category : 'Iceberg-Changes',
	#package : 'Iceberg',
	#tag : 'Changes'
}

{ #category : 'event handling' }
IceSystemEventListener class >> announceModifiedRepositories: aBlock [
	"aBlock answers whether it modified the working copy that it receives"

	IceRepository registry do: [ :repository |
		(aBlock value: repository workingCopy) ifTrue: [
			Iceberg announcer announce: (IceRepositoryModified for: repository) ] ]
]

{ #category : 'event handling' }
IceSystemEventListener class >> handleClassChange: aClassChange [

	"We should take care not only about the class package but also the package of the methods extending that class."
	self handlePackagesChange: aClassChange packagesAffected

]

{ #category : 'event handling' }
IceSystemEventListener class >> handleMethodChange: aMethodChange [

	self handlePackagesChange: aMethodChange packagesAffected
]

{ #category : 'system annoucements' }
IceSystemEventListener class >> handleMethodModified: aMethodChange [
	
	|oldMethod methodAfter|
	oldMethod := aMethodChange oldMethod .
	methodAfter := aMethodChange methodAffected .
	oldMethod sourceCode ~= methodAfter sourceCode ifTrue: [ self handlePackagesChange: aMethodChange packagesAffected ] 
]

{ #category : 'event handling' }
IceSystemEventListener class >> handlePackageChange: aPackageChange [

	self handlePackagesChange: aPackageChange packagesAffected
]

{ #category : 'event handling' }
IceSystemEventListener class >> handlePackageRemoved: aPackageRemoved [

	self announceModifiedRepositories: [ :workingCopy | workingCopy notifyPackageRemoved: aPackageRemoved ]
]

{ #category : 'event handling' }
IceSystemEventListener class >> handlePackageRenamed: aPackageRenamed [

	self announceModifiedRepositories: [ :workingCopy | workingCopy notifyPackageRenamed: aPackageRenamed ]
]

{ #category : 'event handling' }
IceSystemEventListener class >> handlePackagesChange: packages [

	IceRepository registry do: [ :repository | | changed |
		changed := false.
		packages do: [ :each | changed := changed | (each isNotNil and: [ repository notifyPackageModified: each name ]) ].
		changed ifTrue: [ 	Iceberg announcer announce: (IceRepositoryModified for: repository) ]]
]

{ #category : 'event handling' }
IceSystemEventListener class >> handleVersionLoaded: ann [
	"When monticello finishes to load a package, we need to verify its status to mark them as dirty or 
	 not dirty as they apply."

	| package |
	"this is ugly, but since I do not have a package I need to look for it"
	package := self packageOrganizer packageMatchingExtensionName: ann label.

	"The package can be nil"
	package ifNil: [ ^ self ].


	IceRepository registry do: [ :repository |
		(repository includesPackageNamed: package name) ifTrue: [
			| icePackage isDirty |
			icePackage := repository packageNamed: package name.
			self flag: #pharoTodo. "Ugly hack. Should enhance for next version"
			isDirty := repository workingCopy referenceCommit isUnknownCommit
				           ifTrue: [ true ]
				           ifFalse: [
					           | diff |
					           diff := repository workingCopy referenceCommit diffToWorkingCopyForPackage: icePackage.
					           diff includesPackageNamed: package name ].
			icePackage beDirty: isDirty.
			Iceberg announcer announce: (IceRepositoryModified for: repository) ] ]
]

{ #category : 'class initialization' }
IceSystemEventListener class >> initialize [
	"Loading Iceberg over an older version runs me only when my source changed, so change me too when you change #registerSystemAnnouncements."

	self registerSystemAnnouncements
]

{ #category : 'class initialization' }
IceSystemEventListener class >> registerSystemAnnouncements [

	self unregisterSystemAnnouncements.

	self codeChangeAnnouncer weak
		when: ClassAnnouncement send: #handleClassChange: to: self;
		when: MethodAdded send: #handleMethodChange: to: self;
		when: MethodRecategorized send: #handleMethodChange: to: self;
		when: MethodRemoved send: #handleMethodChange: to: self;
		when: MethodRepackaged send: #handleMethodChange: to: self;
		when: MethodModified send: #handleMethodModified: to: self;
		when: PackageRemoved send: #handlePackageRemoved: to: self;
		when: PackageRenamed send: #handlePackageRenamed: to: self;
		when: PackageTagAnnouncement send: #handlePackageChange: to: self.

	self codeSupportAnnouncer weak when: MCVersionLoaderStopped send: #handleVersionLoaded: to: self
]

{ #category : 'class initialization' }
IceSystemEventListener class >> unregisterSystemAnnouncements [

	self codeSupportAnnouncer unsubscribe: self.
	self codeChangeAnnouncer unsubscribe: self
]
