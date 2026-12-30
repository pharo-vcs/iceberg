"
I'm a repair action to locate the directory were a repository resides.

I'm active when repository can not be located in disk.

Notice that doing this can lead you to another situation that needs repair (like a detached status)
"
Class {
	#name : 'IceTipRepairLocateRepository',
	#superclass : 'IceTipRepairAction',
	#category : 'Iceberg-TipUI-Commands',
	#package : 'Iceberg-TipUI',
	#tag : 'Commands'
}

{ #category : 'accessing' }
IceTipRepairLocateRepository class >> help [
	^ 'Locate this repository in your file system.

This situation happens when iceberg cannot find the repository in disk.

This action will very probably let you in a detached status, because this only changes the location of the repository, but it does not affect the current commit (HEAD) or the current branch.
You will need to re-synchronize your repository with another repair action.

This happens if the repository has been removed from the disk or the image was pointing to a repository in another machine (For example, when sharing images with other machines / people).'
]

{ #category : 'accessing' }
IceTipRepairLocateRepository class >> icon [
	^ self iconNamed: #folder
]

{ #category : 'testing' }
IceTipRepairLocateRepository class >> isAvailableFor: aRepository [
	"active when there is no repository directory"
	
	^ aRepository isMissing
]

{ #category : 'accessing' }
IceTipRepairLocateRepository class >> order [
	^ 10
]

{ #category : 'accessing' }
IceTipRepairLocateRepository class >> title [
	^ 'Locate this repository in your file system'
]

{ #category : 'execution' }
IceTipRepairLocateRepository >> basicExecute [

	| dialog |
	dialog := (IceTipLocalRepositoryPanel newApplication: context application)
		          location: (self repository location ifNil: [ self defaultLocation ]);
		          yourself.

	dialog asDialogWindow
		okAction: [
				(IceRepositoryCreator isGitRoot: dialog location)
					ifTrue: [
							dialog validate.
							self repositoryModel updateLocation: dialog location.
							true ]
					ifFalse: [ self application inform: (self notAGitRepositoryMessageFor: dialog location) ] ];
		open.
]

{ #category : 'private' }
IceTipRepairLocateRepository >> defaultLocation [
	^ IceLibgitRepository repositoriesLocation
]

{ #category : 'execution' }
IceTipRepairLocateRepository >> defaultSubdirectory [
	^ IceLibgitRepository defaultCodeSubdirectory
]

{ #category : 'private' }
IceTipRepairLocateRepository >> notAGitRepositoryMessageFor: aLocation [
	"Answer the warning shown when the chosen folder is not the root of a git repository"

	^ aLocation fullName , ' is not a git repository'
]
