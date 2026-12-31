'From Cuis7.11 [latest update: #8442] on 31 December 2026 at 7:16:19 pm'!
'Description Add test for a send inside a guard reaching only the methods of the classes the guard leaves its receiver'!
!provides: 'MCPServerLiveTypingTests' '1.21.0'!
!requires: 'MCPServerTests' '0.0.0' '*.*.*'!
!requires: 'MCPServerLiveTyping' '0.0.0' '*.*.*'!
SystemOrganization addCategory: #MCPServerLiveTypingTests!


!classDefinition: #MCPLiveTypingToolBoxTest category: #MCPServerLiveTypingTests!
MCPToolBoxTest subclass: #MCPLiveTypingToolBoxTest
	instanceVariableNames: 'probeClass'
	classVariableNames: ''
	poolDictionaries: ''
	category: 'MCPServerLiveTypingTests'!
!classDefinition: 'MCPLiveTypingToolBoxTest class' category: #MCPServerLiveTypingTests!
MCPLiveTypingToolBoxTest class
	instanceVariableNames: ''!


!MCPLiveTypingToolBoxTest methodsFor: 'running' stamp: 'HAW 7/Sep/2026, 9:49:28 pm (UTC)'!
setUp

	super setUp.
	probeClass := Object subclass: #MCPLiveTypingProbe
		instanceVariableNames: 'held'
		classVariableNames: ''
		poolDictionaries: ''
		category: self classCategoryOfTestData.
	probeClass compile: 'mcpHold: anObject

	held := anObject.
	^held' classified: 'probing'.
	probeClass compile: 'mcpAnswerSelf

	^self' classified: 'probing'.
	(probeClass >> #mcpHold:) initializeTypeInformation.
	(probeClass >> #mcpAnswerSelf) initializeTypeInformation! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 31/Dec/2026, 10:15:09 pm (UTC)'!
compileProbeSendingToWhatItIsHanded

	"The send is not guarded against nil, so that nil stays among the types of its receiver where the send is written. Nil does not understand it, and that is handled."

	probeClass compile: 'mcpSendTo: anObject

	^[ anObject mcpAnswered ] on: MessageNotUnderstood do: [ :aMessageNotUnderstood | nil ]' classified: 'probing'.
	(probeClass >> #mcpSendTo:) initializeTypeInformation! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 25/Aug/2026, 10:37:32 am (UTC)'!
defineProbeHierarchy

	"A root that implements the selector, a subclass that overrides it, and a caller that sends
	it to itself and to something LiveTyping never saw hold anything."

	| childClass |

	probeClass compile: 'mcpAnswered

	^1' classified: 'probing'.
	probeClass compile: 'mcpCaller

	| anythingElse |

	self mcpAnswered.
	false ifTrue: [ anythingElse mcpAnswered ]' classified: 'probing'.
	childClass := probeClass subclass: #MCPLiveTypingProbeChild
		instanceVariableNames: ''
		classVariableNames: ''
		poolDictionaries: ''
		category: self classCategoryOfTestData.
	childClass compile: 'mcpAnswered

	^2' classified: 'probing'.
	(probeClass >> #mcpCaller) initializeTypeInformation.
	probeClass new mcpCaller.

	^childClass
! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 28/Dec/2026, 8:18:10 pm (UTC)'!
defineProbeStranger

	"A class outside the hierarchy of the probe that implements the selector too."

	| strangerClass |

	strangerClass := Object subclass: #MCPLiveTypingStranger
		instanceVariableNames: ''
		classVariableNames: ''
		poolDictionaries: ''
		category: self classCategoryOfTestData.
	strangerClass compile: 'mcpAnswered

	^3' classified: 'probing'.

	^strangerClass! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 25/Sep/2026, 3:08:51 pm (UTC)'!
definitionAnswerOfTheProbe

	^(self jsonAnswerOf: MCPModelStructureToolBox classDefinitionsToolName with: (Dictionary new
		at: 'classNames' put: 'MCPLiveTypingProbe';
		yourself)) at: 'MCPLiveTypingProbe'! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 28/Dec/2026, 8:18:10 pm (UTC)'!
sendFromTheProbeToAChildAndAStranger

	| childClass strangerClass |

	childClass := self defineProbeHierarchy.
	strangerClass := self defineProbeStranger.
	self compileProbeSendingToWhatItIsHanded.
	probeClass new
		mcpSendTo: childClass new;
		mcpSendTo: strangerClass new! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 31/Dec/2026, 10:15:09 pm (UTC)'!
sendFromTheProbeToAChildAndAStrangerInsideAGuardForProbes

	| childClass strangerClass |

	childClass := self defineProbeHierarchy.
	strangerClass := self defineProbeStranger.
	probeClass compile: 'mcpSendWhenAProbeTo: anObject

	^(anObject isKindOf: MCPLiveTypingProbe) ifTrue: [ anObject mcpAnswered ]' classified: 'probing'.
	(probeClass >> #mcpSendWhenAProbeTo:) initializeTypeInformation.
	probeClass new
		mcpSendWhenAProbeTo: childClass new;
		mcpSendWhenAProbeTo: strangerClass new! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 28/Dec/2026, 8:18:46 pm (UTC)'!
sendFromTheProbeToAChildAndNil

	| childClass |

	childClass := self defineProbeHierarchy.
	self compileProbeSendingToWhatItIsHanded.
	probeClass new
		mcpSendTo: childClass new;
		mcpSendTo: nil! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 31/Dec/2026, 10:15:09 pm (UTC)'!
sendFromTheProbeToAChildAndNilInsideAGuardAgainstNil

	| childClass |

	childClass := self defineProbeHierarchy.
	probeClass compile: 'mcpSendWhenNotNilTo: anObject

	^anObject ifNotNil: [ anObject mcpAnswered ]' classified: 'probing'.
	(probeClass >> #mcpSendWhenNotNilTo:) initializeTypeInformation.
	probeClass new
		mcpSendWhenNotNilTo: childClass new;
		mcpSendWhenNotNilTo: nil! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 31/Dec/2026, 10:15:09 pm (UTC)'!
sendOfTheProbeInsideAGuardAgainstNil

	^(self jsonAnswerOf: MCPLiveTypingToolBox messageSendsOfMethodToolName with: (Dictionary new
		at: 'className' put: 'MCPLiveTypingProbe';
		at: 'selector' put: 'mcpSendWhenNotNilTo:';
		at: 'sentSelector' put: 'mcpAnswered';
		yourself)) first! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 28/Dec/2026, 8:18:10 pm (UTC)'!
sendOfTheProbeToWhatItIsHanded

	^(self jsonAnswerOf: MCPLiveTypingToolBox messageSendsOfMethodToolName with: (Dictionary new
		at: 'className' put: 'MCPLiveTypingProbe';
		at: 'selector' put: 'mcpSendTo:';
		at: 'sentSelector' put: 'mcpAnswered';
		yourself)) first! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 25/Sep/2026, 3:08:52 pm (UTC)'!
sendersAnswerOfTheProbeSelector

	^(self jsonAnswerOf: MCPSearchToolBox sendersOfToolName with: (Dictionary new
		at: 'selectors' put: 'mcpAnswered';
		at: 'className' put: 'MCPLiveTypingProbe';
		yourself)) at: 'mcpAnswered'! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 25/Sep/2026, 3:08:56 pm (UTC)'!
sendsOfTheProbeCaller

	^self jsonAnswerOf: MCPLiveTypingToolBox messageSendsOfMethodToolName with: (Dictionary new
		at: 'className' put: 'MCPLiveTypingProbe';
		at: 'selector' put: 'mcpCaller';
		yourself)! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 25/Sep/2026, 3:08:51 pm (UTC)'!
sourceAnswerOfTheProbe

	^(self jsonAnswerOf: MCPModelStructureToolBox methodSourcesToolName with: (Dictionary new
		at: 'methods' put: 'MCPLiveTypingProbe>>mcpHold:';
		yourself)) at: 'MCPLiveTypingProbe>>#mcpHold:'! !

!MCPLiveTypingToolBoxTest methodsFor: 'test support' stamp: 'HAW 28/Dec/2026, 8:16:39 pm (UTC)'!
typesOfTheProbeInstanceVariable

	^self jsonAnswerOf: MCPLiveTypingToolBox typesOfInstanceVariableToolName with: (Dictionary new
		at: 'className' put: 'MCPLiveTypingProbe';
		at: 'variableName' put: 'held';
		yourself)! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:56 pm (UTC)'!
testAClassThatAnswersTheSelectorNowhereIsLeftOutUnlessAskedFor

	self defineProbeHierarchy.

	self
		assert: (self jsonAnswerOf: MCPLiveTypingToolBox actualImplementorsOfToolName with: (Dictionary new
			at: 'className' put: 'MCPLiveTypingProbe';
			at: 'selector' put: 'mcpNeverImplemented';
			yourself))
		equals: #().

	self
		assert: (self jsonAnswerOf: MCPLiveTypingToolBox actualImplementorsOfToolName with: (Dictionary new
			at: 'className' put: 'MCPLiveTypingProbe';
			at: 'selector' put: 'mcpNeverImplemented';
			at: 'includingPossible' put: 'true';
			yourself)) size
		equals: 1

! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:56 pm (UTC)'!
testAMethodThatAnswersItsReceiverSaysSo

	probeClass new mcpAnswerSelf.

	self
		assert: (self jsonAnswerOf: MCPLiveTypingToolBox returnTypesOfMethodToolName with: (Dictionary new
			at: 'className' put: 'MCPLiveTypingProbe';
			at: 'selector' put: 'mcpAnswerSelf';
			yourself))
		equals: #('self')
! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 31/Dec/2026, 10:15:09 pm (UTC)'!
testASendInsideAGuardAgainstNilDoesNotSayNilDoesNotImplementIt

	self sendFromTheProbeToAChildAndNilInsideAGuardAgainstNil.

	self assert: (self sendOfTheProbeInsideAGuardAgainstNil at: 'incompleteTypeInfo') isEmpty! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 31/Dec/2026, 10:15:09 pm (UTC)'!
testASendInsideAGuardReachesOnlyTheMethodsOfTheClassesTheGuardLeavesItsReceiver

	| sendInsideTheGuard |

	self sendFromTheProbeToAChildAndAStrangerInsideAGuardForProbes.

	sendInsideTheGuard := (self jsonAnswerOf: MCPLiveTypingToolBox messageSendsOfMethodToolName with: (Dictionary new
		at: 'className' put: 'MCPLiveTypingProbe';
		at: 'selector' put: 'mcpSendWhenAProbeTo:';
		at: 'sentSelector' put: 'mcpAnswered';
		yourself)) first.

	self
		assert: (sendInsideTheGuard at: 'implementors')
		equals: #('MCPLiveTypingProbe mcpAnswered' 'MCPLiveTypingProbeChild mcpAnswered')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 31/Dec/2026, 10:15:09 pm (UTC)'!
testASendInsideAGuardSaysTheClassesTheGuardLeavesItsReceiver

	self sendFromTheProbeToAChildAndNilInsideAGuardAgainstNil.

	self
		assert: (self sendOfTheProbeInsideAGuardAgainstNil at: 'receiverTypes')
		equals: #('MCPLiveTypingProbeChild')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 8/Sep/2026, 11:15:31 pm (UTC)'!
testASendReachesTheMethodsItsReceiverClassesReallyImplement

	self defineProbeHierarchy.

	self
		assert: (self sendsOfTheProbeCaller first at: 'implementors')
		equals: #('MCPLiveTypingProbe mcpAnswered' 'MCPLiveTypingProbeChild mcpAnswered')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:18:27 pm (UTC)'!
testASendReachesTheMethodsOfEveryClassItsReceiverHeldWhenTheyShareNoHierarchy

	self sendFromTheProbeToAChildAndAStranger.

	self
		assert: (self sendOfTheProbeToWhatItIsHanded at: 'implementors')
		equals: #('MCPLiveTypingProbe mcpAnswered' 'MCPLiveTypingProbeChild mcpAnswered' 'MCPLiveTypingStranger mcpAnswered')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 8/Sep/2026, 11:15:33 pm (UTC)'!
testASendSaysTheClassesItAnswered

	self defineProbeHierarchy.

	self
		assert: (self sendsOfTheProbeCaller first at: 'returnTypes')
		equals: #('SmallInteger')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 8/Sep/2026, 11:15:29 pm (UTC)'!
testASendSaysTheClassesItsReceiverHeld

	self defineProbeHierarchy.

	self
		assert: (self sendsOfTheProbeCaller first at: 'receiverTypes')
		equals: #('MCPLiveTypingProbe')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:23:54 pm (UTC)'!
testASendSaysTheUnrelatedClassesItsReceiverHeldLedByAny

	self sendFromTheProbeToAChildAndAStranger.

	self
		assert: (self sendOfTheProbeToWhatItIsHanded at: 'receiverTypes')
		equals: (Array
			with: LiveType anyTypeMark
			with: 'MCPLiveTypingProbeChild'
			with: 'MCPLiveTypingStranger')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 8/Sep/2026, 11:15:36 pm (UTC)'!
testASendToSomethingLiveTypingNeverSawReachesNoMethod

	| sendToAnythingElse |

	self defineProbeHierarchy.
	sendToAnythingElse := self sendsOfTheProbeCaller last.

	self assert: (sendToAnythingElse at: 'receiverTypes') isEmpty.
	self assert: (sendToAnythingElse at: 'implementors') isEmpty! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:18:46 pm (UTC)'!
testASendToSomethingThatWasAlsoNilReachesOnlyTheMethodsOfTheClassesItHeld

	self sendFromTheProbeToAChildAndNil.

	self
		assert: (self sendOfTheProbeToWhatItIsHanded at: 'implementors')
		equals: #('MCPLiveTypingProbe mcpAnswered' 'MCPLiveTypingProbeChild mcpAnswered')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:19:04 pm (UTC)'!
testASendToSomethingThatWasAlsoNilSaysNilDoesNotImplementIt

	self sendFromTheProbeToAChildAndNil.

	self
		assert: (self sendOfTheProbeToWhatItIsHanded at: 'incompleteTypeInfo')
		equals: #('#mcpAnswered not implemented in UndefinedObject')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:09:17 pm (UTC)'!
testAServerAnswersTheToolUnwrappedWhenItIsGivenNoDecorator

	| aServer |

	aServer := MCPServer
		servingOver: MCPTransportMock new
		smalltalk: Smalltalk
		providing: MCPServer defaultToolBoxClasses
		decoratedBy: #().

	self deny: ((aServer toolNamed: MCPMethodTypesDecorator decoratedToolName) description
		includesSubString: MCPLiveTypingToolBox howTypesAreListedDescription)! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:09:17 pm (UTC)'!
testAServerAnswersTheToolWrappedByTheDecoratorItIsGiven

	| aServer |

	aServer := MCPServer
		servingOver: MCPTransportMock new
		smalltalk: Smalltalk
		providing: MCPServer defaultToolBoxClasses
		decoratedBy: (Array with: MCPMethodTypesDecorator).

	self assert: ((aServer toolNamed: MCPMethodTypesDecorator decoratedToolName) description
		includesSubString: MCPLiveTypingToolBox howTypesAreListedDescription)! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:17:32 pm (UTC)'!
testAVariableThatHeldAClassListsItsMetaclass

	probeClass new mcpHold: SmallInteger.

	self assert: self typesOfTheProbeInstanceVariable equals: #('SmallInteger class')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:25:16 pm (UTC)'!
testAVariableThatHeldNilSaysSoAtTheEndOfItsTypes

	probeClass new mcpHold: 42.
	probeClass new mcpHold: nil.

	self
		assert: self typesOfTheProbeInstanceVariable
		equals: (Array with: 'SmallInteger' with: LiveType canBeNilMark)! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:23:54 pm (UTC)'!
testAVariableThatHeldUnrelatedClassesAndNilIsLedByAnyAndSaysNilAtTheEnd

	probeClass new
		mcpHold: 42;
		mcpHold: 'a string';
		mcpHold: nil.

	self
		assert: self typesOfTheProbeInstanceVariable
		equals: (Array
			with: LiveType anyTypeMark
			with: 'SmallInteger'
			with: 'String'
			with: LiveType canBeNilMark)! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:23:54 pm (UTC)'!
testAVariableThatOnlyHeldNilSaysJustThat

	probeClass new mcpHold: nil.

	self
		assert: self typesOfTheProbeInstanceVariable
		equals: (Array with: LiveType canBeNilMark)! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:23:54 pm (UTC)'!
testAnInstanceVariableThatHeldNilInASubclassSaysSoAtTheEndOfItsTypes

	| childClass |

	childClass := self defineProbeHierarchy.
	childClass new
		mcpHold: 42;
		mcpHold: nil.

	self
		assert: self typesOfTheProbeInstanceVariable
		equals: (Array with: 'SmallInteger' with: LiveType canBeNilMark)! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:25:16 pm (UTC)'!
testAnInstanceVariableThatHeldNothingHasNoTypes

	self
		assert: self typesOfTheProbeInstanceVariable
		equals: #()
! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:56 pm (UTC)'!
testAskingForThePossibleSendersListsTheOnesOnlyGuessedAt

	| withPossible |

	self defineProbeHierarchy.

	withPossible := self jsonAnswerOf: MCPLiveTypingToolBox actualSendersOfToolName with: (Dictionary new
		at: 'className' put: 'MCPLiveTypingProbe';
		at: 'selector' put: 'mcpAnswered';
		at: 'includingPossible' put: 'true';
		yourself).

	self assert: withPossible size equals: 2
! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:56 pm (UTC)'!
testEveryInstanceVariableOfAClassIsAnsweredWithTheClassesItHeld

	probeClass new mcpHold: 42.

	self
		assert: (self jsonAnswerOf: MCPLiveTypingToolBox typesOfEveryInstanceVariableToolName with: (Dictionary new
			at: 'className' put: 'MCPLiveTypingProbe';
			yourself))
		equals: (Dictionary new at: 'held' put: #('SmallInteger'); yourself)
! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:09:17 pm (UTC)'!
testStepNamingDecoratedToolWithClientPrefixRunsDecorator

	| aServer step answer |

	aServer := MCPServer
		servingOver: MCPTransportMock new
		smalltalk: Smalltalk
		providing: MCPServer defaultToolBoxClasses
		decoratedBy: (Array with: MCPMethodTypesDecorator).
	step := Dictionary new
		at: 'tool' put: 'mcp__Cuis__' , MCPMethodTypesDecorator decoratedToolName;
		at: 'arguments' put: (self arguments: 'methods' being: 'Object>>yourself');
		yourself.

	answer := aServer
		executeTool: MCPImageToolBox batchToolName
		arguments: (self arguments: 'steps' being: { step }).

	self assert: (answer includesSubString: '"returns"')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:56 pm (UTC)'!
testTheActualImplementorsAreTheOnesTheSelectorCouldReallyReach

	self defineProbeHierarchy.

	self
		assert: (self jsonAnswerOf: MCPLiveTypingToolBox actualImplementorsOfToolName with: (Dictionary new
			at: 'className' put: 'MCPLiveTypingProbe';
			at: 'selector' put: 'mcpAnswered';
			yourself))
		equals: #('MCPLiveTypingProbe mcpAnswered' 'MCPLiveTypingProbeChild mcpAnswered')
! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:56 pm (UTC)'!
testTheActualSendersAreTheOnesSeenSendingItToThisClass

	self defineProbeHierarchy.

	self
		assert: (self jsonAnswerOf: MCPLiveTypingToolBox actualSendersOfToolName with: (Dictionary new
			at: 'className' put: 'MCPLiveTypingProbe';
			at: 'selector' put: 'mcpAnswered';
			yourself))
		equals: #('MCPLiveTypingProbe mcpCaller')
! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 1/Sep/2026, 12:16:37 pm (UTC)'!
testTheDefinitionOfAClassCarriesTheClassesItsInstanceVariablesHeld

	probeClass new mcpHold: 42.

	self
		assert: ((self definitionAnswerOfTheProbe at: 'instanceVariableTypes') at: 'held')
		equals: #('SmallInteger')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 1/Sep/2026, 12:16:44 pm (UTC)'!
testTheDefinitionOfAClassIsStillAnsweredWhenTheTypesAreAddedToIt

	probeClass new mcpHold: 42.

	self assert: (self definitionAnswerOfTheProbe at: 'superclass') equals: 'Object'! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:52 pm (UTC)'!
testTheImplementorsOfASelectorAreNotNarrowedWhenNoClassIsNamed

	self defineProbeHierarchy.

	self
		deny: (((self jsonAnswerOf: MCPSearchToolBox implementorsOfToolName with: (Dictionary new
			at: 'selectors' put: 'mcpAnswered';
			yourself)) at: 'mcpAnswered') includesKey: 'actual')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:52 pm (UTC)'!
testTheImplementorsOfASelectorCarryTheOnesASendToAClassCanReach

	"The stranger writes the same selector and is in no hierarchy with the probe, so a send to
	a probe cannot reach it however much the name matches."

	| strangerClass |

	self defineProbeHierarchy.
	strangerClass := Object subclass: #MCPLiveTypingStranger
		instanceVariableNames: ''
		classVariableNames: ''
		poolDictionaries: ''
		category: self classCategoryOfTestData.
	strangerClass compile: 'mcpAnswered

	^3' classified: 'probing'.

	self
		deny: ((((self jsonAnswerOf: MCPSearchToolBox implementorsOfToolName with: (Dictionary new
			at: 'selectors' put: 'mcpAnswered';
			at: 'className' put: 'MCPLiveTypingProbe';
			yourself)) at: 'mcpAnswered') at: 'actual') includes: 'MCPLiveTypingStranger mcpAnswered')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:56 pm (UTC)'!
testTheReturnTypesOfAMethodAreTheClassesItAnswered

	probeClass new mcpHold: 42.

	self
		assert: (self jsonAnswerOf: MCPLiveTypingToolBox returnTypesOfMethodToolName with: (Dictionary new
			at: 'className' put: 'MCPLiveTypingProbe';
			at: 'selector' put: 'mcpHold:';
			yourself))
		equals: #('SmallInteger')
! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 11/Sep/2026, 2:17:04 pm (UTC)'!
testTheSendersOfASelectorAreStillAnsweredWhenTheActualOnesAreAddedToThem

	self defineProbeHierarchy.

	self assert: ((self sendersAnswerOfTheProbeSelector at: 'methods') includes: 'MCPLiveTypingProbe mcpCaller')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 11/Sep/2026, 2:17:04 pm (UTC)'!
testTheSendersOfASelectorCarryTheOnesReallySendingIt

	"The caller writes the selector twice, and only one of them is a send to an object that
	implements it, so listing the senders finds it once and the actual ones tell which."

	self defineProbeHierarchy.

	self assert: (self sendersAnswerOfTheProbeSelector at: 'actual') equals: #('MCPLiveTypingProbe mcpCaller')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 8/Sep/2026, 11:15:27 pm (UTC)'!
testTheSendsOfAMethodAreListedWithTheirReceiverInTheOrderTheyAreWritten

	self defineProbeHierarchy.

	self
		assert: (self sendsOfTheProbeCaller collect: [ :eachSend | eachSend at: 'receiver' ])
		equals: #('self' 'anythingElse')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:56 pm (UTC)'!
testTheSendsOfAMethodCanBeNarrowedToOneSelector

	| narrowedSends |

	probeClass compile: 'mcpTwoSends

	^self mcpAnswerSelf printString' classified: 'probing'.

	narrowedSends := self jsonAnswerOf: MCPLiveTypingToolBox messageSendsOfMethodToolName with: (Dictionary new
		at: 'className' put: 'MCPLiveTypingProbe';
		at: 'selector' put: 'mcpTwoSends';
		at: 'sentSelector' put: 'printString';
		yourself).

	self assert: (narrowedSends collect: [ :eachSend | eachSend at: 'selector' ]) equals: #('printString')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 27/Aug/2026, 7:07:59 pm (UTC)'!
testTheSourceOfAMethodCarriesTheClassesItAnswered

	probeClass new mcpHold: 42.

	self assert: (self sourceAnswerOfTheProbe at: 'returns') equals: #('SmallInteger')
! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 27/Aug/2026, 7:07:59 pm (UTC)'!
testTheSourceOfAMethodCarriesTheClassesItsParametersHeld

	probeClass new mcpHold: 42.

	self assert: ((self sourceAnswerOfTheProbe at: 'variables') at: 'anObject') equals: #('SmallInteger')

! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 1/Sep/2026, 12:18:00 pm (UTC)'!
testTheSourceOfAMethodCarriesTheClassesTheInstanceVariablesHeld

	"The variables of a method and the instance variables of its class go in the same field
	because a temporary cannot shadow an instance variable in Cuis."

	probeClass new mcpHold: 42.

	self
		assert: ((self sourceAnswerOfTheProbe at: 'variables') at: 'held')
		equals: #('SmallInteger')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 27/Aug/2026, 7:07:59 pm (UTC)'!
testTheSourceOfAMethodIsStillAnsweredWhenTheTypesAreAddedToIt

	probeClass new mcpHold: 42.

	self
		assert: (self sourceAnswerOfTheProbe at: 'source')
		equals: (probeClass sourceCodeAt: #mcpHold:) asString
! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 25/Sep/2026, 3:08:56 pm (UTC)'!
testTheToolsAreOfferedByEveryServer

	| serverWithEveryTool |

	serverWithEveryTool := MCPServer servingOver: MCPTransportMock new.

	self assert: ((serverWithEveryTool toolDefinitions collect: [ :eachDefinition | eachDefinition at: 'name' ])
		includesAllOf: {
			MCPLiveTypingToolBox typesOfInstanceVariableToolName.
			MCPLiveTypingToolBox typesOfEveryInstanceVariableToolName.
			MCPLiveTypingToolBox typesOfMethodVariableToolName.
			MCPLiveTypingToolBox returnTypesOfMethodToolName.
			MCPLiveTypingToolBox messageSendsOfMethodToolName })! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:23:54 pm (UTC)'!
testTheTypesOfAParameterAreTheClassesItWasSent

	probeClass new mcpHold: 42.
	probeClass new mcpHold: 'a string'.

	self
		assert: (self jsonAnswerOf: MCPLiveTypingToolBox typesOfMethodVariableToolName with: (Dictionary new
			at: 'className' put: 'MCPLiveTypingProbe';
			at: 'selector' put: 'mcpHold:';
			at: 'variableName' put: 'anObject';
			yourself))
		equals: (Array with: LiveType anyTypeMark with: 'SmallInteger' with: 'String')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:25:16 pm (UTC)'!
testTheTypesOfAVariableAreLedByTheClassTheyAllInheritFrom

	probeClass new mcpHold: 42.
	probeClass new mcpHold: 1000000000000000000000.

	self
		assert: self typesOfTheProbeInstanceVariable
		equals: #('Integer' 'LargePositiveInteger' 'SmallInteger')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:23:54 pm (UTC)'!
testTheTypesOfAVariableAreListedInAlphabeticalOrderWhateverTheOrderItHeldThemIn

	probeClass new
		mcpHold: 'a string';
		mcpHold: 42.

	self
		assert: self typesOfTheProbeInstanceVariable
		equals: (Array with: LiveType anyTypeMark with: 'SmallInteger' with: 'String')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tests' stamp: 'HAW 28/Dec/2026, 8:25:16 pm (UTC)'!
testTheTypesOfAnInstanceVariableAreTheClassesItHeld

	probeClass new mcpHold: 42.
	probeClass new mcpHold: 'a string'.

	self
		assert: self typesOfTheProbeInstanceVariable
		equals: (Array with: LiveType anyTypeMark with: 'SmallInteger' with: 'String')! !

!MCPLiveTypingToolBoxTest methodsFor: 'tools under test' stamp: 'HAW 25/Sep/2026, 3:09:17 pm (UTC)'!
toolBoxClasses

	^{ MCPModelStructureToolBox. MCPSearchToolBox. MCPLiveTypingToolBox }! !

!MCPLiveTypingToolBoxTest methodsFor: 'tools under test' stamp: 'HAW 7/Sep/2026, 8:49:51 pm (UTC)'!
toolDecoratorClasses

	^{
		MCPMethodTypesDecorator.
		MCPInstanceVariableTypesDecorator.
		MCPActualSendersDecorator.
		MCPActualImplementorsDecorator }! !

!MCPLiveTypingToolBoxTest class methodsFor: 'test data' stamp: 'HAW 24/Aug/2026, 11:39:00 pm (UTC)'!
classCategoryOfTestData

	^'__MCPLiveTypingTestData__'
! !

!MCPLiveTypingToolBoxTest class methodsFor: 'test data' stamp: 'HAW 7/Sep/2026, 10:27:18 pm (UTC)'!
classNamePrefixOfTestData

	^'MCPLiveTyping'! !
