//
//  SetupView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 15.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "SetupView_iPad.h"
#import "RootView_iPad.h"

@interface SetupView_iPad ()

@end

@implementation SetupView_iPad
@synthesize header, mode;

#pragma mark -
#pragma mark LOAD
- (void)viewDidLoad
{
    [super viewDidLoad];
    
    UIBarButtonItem *settingsButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-settings.png"]
                                                                          style:UIBarButtonItemStyleBordered target:self action:@selector(settings:)];
    
    self.navigationItem.rightBarButtonItem = settingsButtonItem;
    
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
    [self.navigationItem setBackBarButtonItem:backButtonItem];
    
    
    
    
    
    
    
    header = NSLocalizedString(@"Listen",nil);
    self.navigationItem.title = header;
    
    appDelegate = (SpeakermateAppDelegate_iPad *)[[UIApplication sharedApplication] delegate];
    
    [startButton setBackgroundImage:[[UIImage imageNamed:@"button-start.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)] forState:UIControlStateNormal];
    startButton.titleLabel.shadowOffset = CGSizeMake (0,-1);
    startButton.titleLabel.shadowColor = [UIColor blackColor];
    [startButton setTitle:NSLocalizedString(@"START", nil) forState:UIControlStateNormal];
    
    connection = [[Connect alloc] init];
    connection.connectionDelegate = self;
    
    mode = @"LISTEN";
    [self refresh];
   
    listenLiveStreamsArray = [NSMutableArray arrayWithObjects:NSLocalizedString(@"Searching...",nil), nil];
    
    savedDataArray = [[NSMutableArray alloc] init];
    listenSavedStreamsArray = [[NSMutableArray alloc] init];
    listenSavedRecordsArray = [[NSMutableArray alloc] init];
    
    
    
    
    savedDataArray = [NSArray arrayWithObjects: NSLocalizedString(@"Broadcasts", nil),
                                                NSLocalizedString(@"Voice records", nil),
                                                nil];
    
    
    speakSetupArray = [NSArray arrayWithObjects:NSLocalizedString(@"Stream name", nil),
                       NSLocalizedString(@"Local recording", nil),
                       NSLocalizedString(@"Forbid recording", nil),
                       NSLocalizedString(@"Access by passcode", nil),
                       @"12345", nil];
    
    [self reloadSavedData];
    
    translateSetupArray = [NSArray arrayWithObjects:@"", nil];
    
    recorderSetupArray = [NSArray arrayWithObjects:@"", nil];
    
    conferenceSetupArray = [NSArray arrayWithObjects: nil];
    
    setupData = [[NSMutableDictionary alloc] init];
    sessionSetupData = [[NSMutableDictionary alloc] init];
    
    [self initSetup];
    
    settingsView = [[SettingsView_iPad alloc] init];
    settingsView.delegate = self;
    
    self.settingsViewPopover = [[UIPopoverController alloc] initWithContentViewController:settingsView];
	self.settingsViewPopover.popoverContentSize = CGSizeMake(320., 400);
	self.settingsViewPopover.delegate = self;
    
    [self registerForNotifications];
    
    votingID = 0;
}

#pragma mark -
#pragma mark METHODS

-(void) initSetup
{
    [setupData setObject:@"setup" forKey:@"id"];
    [setupData setObject:[UIDevice currentDevice].name forKey:@"streamName"];
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"localRecording"];
    [setupData setObject:[NSNumber numberWithBool:YES] forKey:@"allowRecording"];
    [setupData setObject:[NSNumber numberWithBool:YES] forKey:@"allowMessages"];
    [setupData setObject:[NSNumber numberWithBool:YES] forKey:@"allowVoting"];
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"accessByPasscode"];
    [setupData setObject:@"" forKey:@"passcode"];
    [setupData setObject:[NSNumber numberWithBool:![connection activePersonalHotspot]] forKey:@"multicast"];
    [setupData setObject:[NSNumber numberWithInt:12345] forKey:@"udpPort"];
    
    [setupData setObject:[NSNumber numberWithBool:NO] forKey:@"subStream"];
    [setupData setObject:@"" forKey:@"speakerHost"];
    [setupData setObject:[NSNumber numberWithInt:0] forKey:@"speakerPort"];
}

- (void) registerForNotifications {
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (restartBrowser)
                                                 name: @"UIApplicationDidBecomeActiveNotification"
                                               object: nil];
}

- (void) restartBrowser
{
    if ([mode isEqualToString:@"LISTEN"]) {
        [connection startBrowser];
        NSLog(@"Browser restarted!");
    }
}

- (void) getOnAirStatus
{
    [connection monitorOnAirStatus];
    [audioView setOnAirStatus:connection.onAir];
}

-(void) reloadSavedData
{
    [listenSavedStreamsArray removeAllObjects];
    [listenSavedRecordsArray removeAllObjects];
    
    NSFileManager *fileManager = [NSFileManager defaultManager];
    NSArray *dirPaths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
    NSString *docsDir = [dirPaths objectAtIndex:0];
    
    NSArray *savedFiles = [fileManager contentsOfDirectoryAtPath:docsDir error:nil];
    for (NSString *file in savedFiles) {
        if ([file.pathExtension compare:@"wav" options:NSCaseInsensitiveSearch] == NSOrderedSame) {
            
            NSString *fullPath = [docsDir stringByAppendingPathComponent:file];
            NSString *prefix = [[fullPath.lastPathComponent componentsSeparatedByString:@"__"] objectAtIndex:0];
            if ([prefix isEqualToString:@"Stream"]) {
                [listenSavedStreamsArray addObject:fullPath];
            }
            else {
                [listenSavedRecordsArray addObject:fullPath];}
        }
    }
    [setupTable reloadData];
}

- (void) setupSession
{
    sessionSetupData = connection.sessionSetupData;
    audioView.sessionSetupData = sessionSetupData;
    
    if ([[sessionSetupData objectForKey:@"accessByPasscode"] boolValue]) {
        
        passwordViewContriller = [[PasswordView_iPad alloc] initWithNibName:@"PasswordView_iPad" bundle:[NSBundle mainBundle]];
        passwordViewContriller.delegate = self;
        passwordViewContriller.password = [sessionSetupData objectForKey:@"passcode"];
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:passwordViewContriller];
        navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
        [self presentModalViewController:navigationController animated:YES];
        
    }
    else {
        if (connection.restoreConnection == NO) {
            UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:audioView];
            navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
            [self presentModalViewController:navigationController animated:YES];
        }
    }
}

- (BOOL)disablesAutomaticKeyboardDismissal {
    return NO;
}

-(void) settings:(id)sender {
    
   // NSLog(@"Babaka");
	// Set the sender to a UIBarButtonItem.
	UIBarButtonItem *tappedButton = (UIBarButtonItem *)sender;
	
	// If the master list popover is showing, dismiss it before presenting the popover from the bar button item.
	if (self.settingsViewPopover != nil) {
        [self.settingsViewPopover dismissPopoverAnimated:YES];
    }
	
	// If the popover is already showing from the bar button item, dismiss it. Otherwise, present it.
	if (self.settingsViewPopover.popoverVisible == NO) {
		[self.settingsViewPopover presentPopoverFromBarButtonItem:tappedButton permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
	}
	else {
		[self.settingsViewPopover dismissPopoverAnimated:YES];
	}
}

-(void) settingsDismissPopover
{
    [self.settingsViewPopover dismissPopoverAnimated:NO];
}

-(void) refresh
{
    self.navigationItem.title = header;
    streamNameString = nil;
    [connection disconnect];
    
    if ([mode isEqualToString:@"LISTEN"]) {
        setupTable.tableFooterView = nil;
        connection._mode = mode;
        [connection startBrowser];
        [listenLiveStreamsArray removeAllObjects];
        listenLiveStreamsArray = [NSMutableArray arrayWithObjects:NSLocalizedString(@"Searching...",nil), nil];
        needsActivityIndicator = YES;
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        setupTable.tableFooterView = footerView;
    }
    if ([mode isEqualToString:@"TRANSLATE"]) {
        setupTable.tableFooterView = footerView;
        connection._mode = mode;
        [connection startBrowser];
        [listenLiveStreamsArray removeAllObjects];
        listenLiveStreamsArray = [NSMutableArray arrayWithObjects:NSLocalizedString(@"Searching...",nil), nil];
        needsActivityIndicator = YES;
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        setupTable.tableFooterView = footerView;
    }
    
    if ([mode isEqualToString:@"CONFERENCE"]) {
        setupTable.tableFooterView = nil;
    }
    
    
    [setupTable reloadData];
    [self.view setNeedsDisplay];
}

- (void)updateServerList {
    
    
    
    needsActivityIndicator = NO;
    listenLiveStreamsArray = connection.serverList;
    
    
    if ([connection.serverList count] ==1) {
        NSNetService* server = [connection.serverList objectAtIndex:0];
        subStreamNameString = [server name];
    }
    
    
    if ([connection.serverList count] == 0) {
        listenLiveStreamsArray = [NSMutableArray arrayWithObjects:NSLocalizedString(@"Searching...",nil), nil];
        needsActivityIndicator = YES;
    }
    [setupTable reloadData];    
    
}

- (void) numberOfListeners
{
    [audioView numberOfListeners:[connection.connectedSockets count]];
    voteViewController.numberOfListenersCount = [connection.connectedSockets count];
    [voteViewController updateNumberOfListeners];
}

- (void) connectionStatus
{
    [audioView connectionStatus:connection.connectStatus];
}

- (void) updateMessagesList
{
    [audioView updateMessages:connection.receivedMessage];
}

- (void)updateMessagesCounter:(NSInteger) index
{
    audioView.messagesCounter = index;
    
}

- (void)sendMessage: (NSDictionary *) message
{
    [connection sendMessage:message];
}

#pragma mark Voting

- (void)sendVotingData:(NSDictionary *) newVotingData
{
    [connection sendVotingData:newVotingData];
    audioView.votingActive = YES;
    if (audioView.recievedAnswersCount >0) {
        audioView.recievedAnswersCount = 0;
    }
}

- (void)sendVotingResult:(NSDictionary *) newVotingResult
{
    [connection sendVotingData:newVotingResult];
}

- (void) recieveVotingData
{
    [self showVotingAlert:connection.receivedVotingData];
}

- (void) recieveVotingResult
{
    [self showVotingResultAlert:connection.receivedVotingData];
}

-(void) showVotingResultAlert:(NSDictionary *) newVotingResult
{
    NSString *votingResultQuestion= [newVotingResult objectForKey:@"question"];
    
    NSMutableArray *answerTypeArray  = [[NSMutableArray alloc] init];
    [answerTypeArray addObject:NSLocalizedString(@"Answered yes", nil)];
    [answerTypeArray addObject:NSLocalizedString(@"Answered no", nil)];
    if ([[newVotingResult objectForKey:@"answerType"] boolValue])
    {
        [answerTypeArray addObject:NSLocalizedString(@"Refrained", nil)];
    }
    
    // Setup answers string
    NSMutableString *answersString = [NSMutableString stringWithFormat:@"%@: %i, %@: %i",
                                      [answerTypeArray objectAtIndex:0],
                                      [[newVotingResult objectForKey:@"yesCount"] integerValue],
                                      [answerTypeArray objectAtIndex:1],
                                      [[newVotingResult objectForKey:@"noCount"] integerValue]];
    if ([[newVotingResult objectForKey:@"answerType"] boolValue])
    {
        NSString *refrainedString = [NSString stringWithFormat:@", %@: %i",
                                     [answerTypeArray objectAtIndex:2],
                                     [[newVotingResult objectForKey:@"refrainCount"] integerValue]];
        [answersString appendString:refrainedString];
    }

    CustomAlertView *votingAlert = [[CustomAlertView alloc] initWithTitle:votingResultQuestion
                                                          message:answersString
                                                         delegate:self
                                                cancelButtonTitle:@"Ok"
                                                otherButtonTitles: nil];
    votingAlert.tag = 2;
    [votingAlert show];
}





- (void) recieveVotingAnswer
{
    audioView.recievedAnswersCount = audioView.recievedAnswersCount + 1;
    [audioView updateTable];
    [voteViewController updateVotingResult:connection.receivedVotingData];
}

-(void) showVotingAlert:(NSDictionary *) newVotingData
{
    NSString *votingQuestionText = [newVotingData objectForKey:@"questionText"];
    votingID = [[newVotingData objectForKey:@"votingID"] integerValue];
    
    NSString *votingTitle = NSLocalizedString(@"Voting", nil);
    if ([[newVotingData objectForKey:@"anonymous"] boolValue]) {
        votingTitle = NSLocalizedString(@"Anonymous voting", nil);
    }
    
    if (![[newVotingData objectForKey:@"answerType"] boolValue]) {
        CustomAlertView *votingAlert = [[CustomAlertView alloc] initWithTitle:votingTitle
                                                              message:votingQuestionText
                                                             delegate:self
                                                    cancelButtonTitle:nil
                                                    otherButtonTitles:NSLocalizedString(@"Yes",nil),
                                    NSLocalizedString(@"No",nil),
                                    nil];
        votingAlert.tag = 1;
        [votingAlert show];
    }
    else {
        CustomAlertView *votingAlert = [[CustomAlertView alloc] initWithTitle:votingTitle
                                                              message:votingQuestionText
                                                             delegate:self
                                                    cancelButtonTitle:nil
                                                    otherButtonTitles:NSLocalizedString(@"Yes",nil),
                                    NSLocalizedString(@"No",nil),
                                    NSLocalizedString(@"Refrain",nil),
                                    nil];
        votingAlert.tag = 1;
        [votingAlert show];
    }
    
}

- (void)alertView:(CustomAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex
{
    if (alertView.tag == 1) {
        NSLog(@"bams");
    NSMutableDictionary *newAnswerObject = [[NSMutableDictionary alloc] init];
    [newAnswerObject setObject:@"votingAnswer" forKey:@"id"];
    [newAnswerObject setObject:[NSNumber numberWithInt:votingID] forKey:@"votingID"];
    if ([[NSUserDefaults standardUserDefaults] objectForKey:@"facebookUser"] !=nil) {
        [newAnswerObject setObject:[[NSUserDefaults standardUserDefaults] objectForKey:@"facebookUser"] forKey:@"name"];
    }
    else {
        [newAnswerObject setObject:[UIDevice currentDevice].name forKey:@"name"];
    }
    [newAnswerObject setObject:[NSNumber numberWithInt:buttonIndex] forKey:@"answer"];
    
    [connection sendVotingAnswer:newAnswerObject];
    }
}

#pragma mark -


- (IBAction) start:(id)sender
{
    AudioServicesPlaySystemSound(0x450);
    
    if (streamNameString == nil) {
        streamNameString = [UIDevice currentDevice].name;
    }
    
    // ============ FOR SPEAK MODE ======================
    
    if ([mode isEqualToString:@"SPEAK"]) {
        NSString * passCheck = [setupData objectForKey:@"passcode"];
        if (![setupData objectForKey:@"passcode"] || passCheck.length == 0) {
            BOOL myBool = NO;
            [setupData setObject:[NSNumber numberWithBool:myBool] forKey:@"accessByPasscode"];
        }
        
        connection._mode = mode;
        connection.streamName = streamNameString;
        connection.sessionSetupData = setupData;
        sessionSetupData = setupData;
        [connection startServer];
        
    }
    // =====================================================
    
    
    // ============ FOR TRANSLATE MODE ======================
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        connection._mode = mode;
        connection.streamName = streamNameString;
        connection.sessionSetupData = setupData;
        sessionSetupData = setupData;
        [connection connect];
        //[connection startServer];
        
    }
    
    // =====================================================
    
    
    
    
    messageViewController = [[MessageView_iPad alloc] initWithNibName:@"MessageView_iPad" bundle:[NSBundle mainBundle]];
    messageViewController.delegate = self;
    voteViewController = [[VoteView_iPad alloc] initWithNibName:@"VoteView_iPad" bundle:[NSBundle mainBundle]];
    voteViewController.delegate = self;
    audioView = [[AudioView_iPad alloc] initWithNibName:@"AudioView_iPad" bundle:[NSBundle mainBundle]];
    audioView.delegate = self;
    audioView.header = header;
    audioView.mode = mode;
    audioView.streamNameString = streamNameString;
    audioView.subStreamNameString = subStreamNameString;
    audioView.messageViewController = messageViewController;
    audioView.voteViewController = voteViewController;
    audioView.sessionSetupData = setupData;
    
    
    if (![mode isEqualToString:@"TRANSLATE"]) {
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:audioView];
        navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
        [self presentModalViewController:navigationController animated:YES];
    }
    // Disable lock screen
    //[[UIApplication sharedApplication] setIdleTimerDisabled:YES];
    
}


- (void)sendUdpData:(NSData *) audioData
{
    [connection sendUdpData:audioData];
}

- (void)recieveUdpData:(NSData *) audioData
{
    [audioView recieveUdpData:audioData];
}



- (IBAction) switchAction:(id)sender
{
    AudioServicesPlaySystemSound(0x450);
    UISwitch *setSwitch = sender;
    switch (setSwitch.tag)
    {
            BOOL myBool;
        case 1:
        {
            myBool = [[setupData objectForKey:@"localRecording"] boolValue];
            [setupData setObject:[NSNumber numberWithBool:!myBool] forKey:@"localRecording"];
            NSLog (@"LocalRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[setupData objectForKey:@"localRecording"] boolValue]]]);
            break;
        }
        case 2:
        {
            myBool = [[setupData objectForKey:@"allowRecording"] boolValue];
            [setupData setObject:[NSNumber numberWithBool:!myBool] forKey:@"allowRecording"];
            NSLog (@"AllowRecording: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[setupData objectForKey:@"allowRecording"] boolValue]]]);
            break;
        }
        /*
        case 3:
        {
            myBool = [[setupData objectForKey:@"allowMessages"] boolValue];
            [setupData setObject:[NSNumber numberWithBool:!myBool] forKey:@"allowMessages"];
            NSLog (@"AllowMessages: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[setupData objectForKey:@"allowMessages"] boolValue]]]);
            break;
        }
        */
        case 3:
        {
            myBool = [[setupData objectForKey:@"accessByPasscode"] boolValue];
            [setupData setObject:[NSNumber numberWithBool:!myBool] forKey:@"accessByPasscode"];
            NSLog (@"AccessByPasscode: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[setupData objectForKey:@"accessByPasscode"] boolValue]]]);
            
            NSMutableArray *insertIndexPaths = [[NSMutableArray alloc] init];
            
            for (int ind = 1; ind <= 1; ind++) {
                NSIndexPath *newPath = [NSIndexPath indexPathForRow:ind inSection:1];
                [insertIndexPaths addObject:newPath];
            }
            
            if ([[setupData objectForKey:@"accessByPasscode"] boolValue])
            {
                [setupTable insertRowsAtIndexPaths:insertIndexPaths withRowAnimation:UITableViewRowAnimationBottom];
            }
            else
            {
                [setupTable deleteRowsAtIndexPaths:insertIndexPaths withRowAnimation:UITableViewRowAnimationBottom];
                [setupData removeObjectForKey:@"passcode"];
            }
            
            [setupTable reloadData];
            
            
            break;
        }
    }
}

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField
{
    return  YES;
}

- (void)textFieldDidBeginEditing:(UITextField *)textField
{
    if (textField.tag== 1) {
        if (streamNameString) {
            textField.text = streamNameString;
        }
    }
    if (textField.tag== 2) {
        if ([setupData objectForKey:@"passcode"]) {
            textField.text = [setupData objectForKey:@"passcode"];
            
        }
    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        if (streamNameString) {
            textField.text = streamNameString;
        }
        if (textField.tag == 3) {
            textField.text = nil;
        }
    }
}

- (BOOL)textFieldShouldReturn:(UITextField *)currentTextField {
    
    [self processTextInput:currentTextField];
    [currentTextField resignFirstResponder];
	return YES;
}


-(IBAction) updateInputText :(UITextField *) currentTextField
{
    if (currentTextField.tag == 1 || currentTextField.tag == 4) {
    [self processTextInput:currentTextField];
    }
}

-(void) processTextInput: (UITextField *) currentTextField
{
    // Stream name and voice record name
    if (currentTextField.tag == 1) {
        streamNameString = currentTextField.text;
        [setupData setObject:currentTextField.text forKey:@"streamName"];
        if (currentTextField.text == nil || currentTextField.text.length ==0) {
            [setupData setObject:[UIDevice currentDevice].name forKey:@"streamName"];
            streamNameString = [UIDevice currentDevice].name;
        }
        
    }
    // Set password
    else if (currentTextField.tag == 2) {
        [setupData setValue:currentTextField.text forKey:@"passcode"];
    }

    // Substream name
    else if (currentTextField.tag == 4) {
        streamNameString = currentTextField.text;
        [setupData setObject:currentTextField.text forKey:@"streamName"];
        if (currentTextField.text == nil || currentTextField.text.length ==0) {
            [setupData setObject:[UIDevice currentDevice].name forKey:@"streamName"];
            streamNameString = [UIDevice currentDevice].name;
        }
    }
}










- (void)audioViewController:(AudioView_iPad *)audioViewController didAudio:(BOOL) audio
{
    //[connection stopServer];
    //[self dismissModalViewControllerAnimated:YES];
    
    if ([mode isEqualToString:@"LISTEN"]) {

        [setupTable reloadData];
        [connection disconnect];
        connection.restoreConnection = NO;
        [connection.reconnectTimer invalidate];
        [self dismissModalViewControllerAnimated:YES];
    }
    
    if ([mode isEqualToString:@"SPEAK"]) {
        [connection stopServer];
        [self initSetup];
        [setupTable reloadData];
        [self dismissModalViewControllerAnimated:YES];
        
    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        //[self updateServerList];
        [setupTable reloadData];
        [connection disconnect];
        [self dismissModalViewControllerAnimated:YES];
        
    }
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        [self dismissModalViewControllerAnimated:YES];
        
    }
    streamNameString = nil;
    [self reloadSavedData];
}

- (void)passwordViewController:(PasswordView_iPad *)passwordViewController didPass:(BOOL) pass
{
    if (pass) {
        //NSLog(@"Ready to start");
        [self dismissModalViewControllerAnimated:NO];
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:audioView];
        navigationController.modalPresentationStyle = UIModalPresentationFormSheet;
        [self presentModalViewController:navigationController animated:YES];
    }
    else {
        //NSLog(@"Just close");
        [self refresh];
        [self dismissModalViewControllerAnimated:YES];
    }
}


#pragma mark -
#pragma mark TABLE

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        return 1;
    }
    if ([mode isEqualToString:@"CONFERENCE"])
    {
        return 0;
    }
    return 2;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if ([mode isEqualToString:@"LISTEN"]) {
        if (section == 0) {
            return [listenLiveStreamsArray count];
        }
        return [savedDataArray count];
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        
        if (section == 0) {
            return 2;
        }
        
        if ([[setupData objectForKey:@"accessByPasscode"] boolValue] == YES) {
            return 3;
        }
        
        return 2;
    }
    if (section == 0) {
        return [listenLiveStreamsArray count];
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        return [recorderSetupArray count];
    }
    if ([mode isEqualToString:@"TRANSLATE"])
    {
    return [translateSetupArray count];
    }
    //return [conferenceSetupArray count];
    return 0;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    if ([mode isEqualToString:@"SPEAK"]) {
        if (section == 0) {
            return 10;}
    }
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        return 15;
    }
    
    return 30;
}


-(NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    NSString *headerString;
    if ([mode isEqualToString:@"LISTEN"]) {
        if (section == 0) {
            headerString = NSLocalizedString(@"Live broadcasts",nil);}
        if (section == 1) {
            headerString = NSLocalizedString(@"Saved data",nil);
        }
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        if (section == 0) {
            headerString = nil;}
        if (section == 1) {
            headerString = NSLocalizedString(@"For recipients",nil);}
    }
    if ([mode isEqualToString:@"TRANSLATE"]) {
        if (section == 0) {
            headerString = NSLocalizedString(@"Live broadcasts",nil);}
        if (section == 1) {
            headerString = NSLocalizedString(@"For recipients",nil);}
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        headerString = nil;
    }
    
    return headerString;
    
    
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    CustomHeader *customHeader = [[CustomHeader alloc] init];
    customHeader.titleLabel.text = [self tableView:tableView titleForHeaderInSection:section];
    return customHeader;
}


- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section{
    return 0;
}



- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    
    static NSString *MyIdentifier = @"MyIdentifier";
    
    CellSetup *cell = (CellSetup *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellSetup" owner:self options:nil];
        cell = cellSetup;
    }
    
    cell.backgroundColor = [UIColor whiteColor];
    
    [cell setTextFieldPlaceholder:NSLocalizedString(@"TITLE", nil)];
    [cell hideIcon:YES];
    
    
    if ([mode isEqualToString:@"LISTEN"]) {
        [cell hideInfoLabel:YES];
        [cell hideTitle:NO];
        [cell hideTitleTextField:YES];
        
        
        if (indexPath.section == 0) {
            
            if (needsActivityIndicator) {
                [cell setTitle:[listenLiveStreamsArray objectAtIndex:0]];
                [cell hideSwitch:YES];
                [cell setTitleColor:YES];
            }
            else {
                NSNetService* server = [listenLiveStreamsArray objectAtIndex:indexPath.row];
                [cell setTitle:[server name]];
                [cell hideSwitch:YES];
                [cell setTitleColor:NO];
            }
            UIImageView *onlineView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 25, 25)];
            onlineView.image = [UIImage imageNamed:@"icon_online.png"];
            cell.accessoryView = onlineView;
            if (needsActivityIndicator) {
                CGRect frame = CGRectMake(0.0, 0.0, 20, 20);
                UIActivityIndicatorView* spinner = [[UIActivityIndicatorView alloc] initWithFrame:frame];
                [spinner startAnimating];
                spinner.activityIndicatorViewStyle = UIActivityIndicatorViewStyleGray;
                [spinner sizeToFit];
                spinner.autoresizingMask = (UIViewAutoresizingFlexibleLeftMargin |
                                            UIViewAutoresizingFlexibleRightMargin |
                                            UIViewAutoresizingFlexibleTopMargin |
                                            UIViewAutoresizingFlexibleBottomMargin);
                cell.accessoryView = spinner;
                
            }
        }
        if (indexPath.section == 1) {
            
            
            // LISTEN SAVED
            
            NSString *nameText = [savedDataArray objectAtIndex:indexPath.row];
            
            [cell setTitle:nameText];
            [cell hideSwitch:YES];
            [cell hideIcon:NO];
            [cell hideInfoLabel:NO];
            
            if (indexPath.row == 0) {
                [cell setIcon:@"icon_stream.png"];
                [cell setInfo:[NSString stringWithFormat:@"%i", [listenSavedStreamsArray count]]];
            }
            if (indexPath.row == 1) {
                [cell setIcon:@"icon_dictaphone.png"];
                [cell setInfo:[NSString stringWithFormat:@"%i", [listenSavedRecordsArray count]]];
            }
            
            cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        }
    }
    
    
    if ([mode isEqualToString:@"SPEAK"]) {
        [cell hideInfoLabel:YES];
        [cell hideTitle:NO];
        [cell hideTitleTextField:YES];
        
        
        if (indexPath.section == 0) {
            [cell setTitle:[speakSetupArray objectAtIndex:indexPath.row]];
            [cell hideSwitch:YES];
            if (indexPath.row == 0) {
                
                [cell hideTitle:YES];
                [cell hideTitleTextField:NO];
                [cell setupTextFieldView:1];
                [cell setStreamName:streamNameString];
                //[cell setTitle:[listenLiveStreamsArray objectAtIndex:0]];
                [cell setTitleColor:NO];
                
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
            }
            
            if (indexPath.row == 1) {
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
                [cell hideSwitch:NO];
                [cell setSwitchTag:(indexPath.row)];
                [cell setSwitchState:[[setupData objectForKey:@"localRecording"] boolValue]];
            }
        }
        if (indexPath.section == 1) {
            [cell setTitle:[speakSetupArray objectAtIndex:indexPath.row+2]];
            [cell hideSwitch:NO];
            [cell setSwitchTag:(indexPath.row+2)];
            if (indexPath.row == 0) {
                [cell setSwitchState:![[setupData objectForKey:@"allowRecording"] boolValue]];
            }
            /*
            if (indexPath.row == 1) {
                [cell setSwitchState:[[setupData objectForKey:@"allowMessages"] boolValue]];
            }
             */
            if (indexPath.row == 1) {
                [cell setSwitchState:[[setupData objectForKey:@"accessByPasscode"] boolValue]];
            }
            if (indexPath.row == 2) {
                [cell hideTitle:YES];
                [cell hideSwitch:YES];
                [cell hideTitleTextField:NO];
                
                [cell setTextFieldPlaceholder:NSLocalizedString(@"SET PASSWORD", nil)];
                [cell setupTextFieldView:2];
            }
            
            if (indexPath.row < 2) {
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
            }
        }
        
    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        [cell hideInfoLabel:YES];
        [cell hideTitle:NO];
        [cell hideTitleTextField:YES];
        
        
        if (indexPath.section == 0) {
            if (needsActivityIndicator) {
                [cell setTitle:[listenLiveStreamsArray objectAtIndex:0]];
                [cell hideSwitch:YES];
                [cell setTitleColor:YES];
            }
            else {
                NSNetService* server = [listenLiveStreamsArray objectAtIndex:indexPath.row];
                [cell setTitle:[server name]];
                [cell hideSwitch:YES];
                [cell setTitleColor:NO];
                
                cell.accessoryView = nil;
                
                CGRect frame = CGRectMake(0.0, 0.0, 30, 30);
                UIImageView* checkmarkView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"checkmark.png"]];
                checkmarkView.frame = frame;
                
                if (indexPath.row == connection.selectedStream) {
                    cell.accessoryView = checkmarkView;
                }
            }
            
            if (needsActivityIndicator) {
                CGRect frame = CGRectMake(0.0, 0.0, 20, 20);
                UIActivityIndicatorView* spinner = [[UIActivityIndicatorView alloc] initWithFrame:frame];
                [spinner startAnimating];
                spinner.activityIndicatorViewStyle = UIActivityIndicatorViewStyleGray;
                [spinner sizeToFit];
                spinner.autoresizingMask = (UIViewAutoresizingFlexibleLeftMargin |
                                            UIViewAutoresizingFlexibleRightMargin |
                                            UIViewAutoresizingFlexibleTopMargin |
                                            UIViewAutoresizingFlexibleBottomMargin);
                cell.accessoryView = spinner;
            }
        }
        
        if (indexPath.section == 1) {
            [cell setTitle:[translateSetupArray objectAtIndex:indexPath.row]];
            [cell hideSwitch:YES];
            if (indexPath.row == 0) {
                [cell hideTitle:YES];
                [cell hideTitleTextField:NO];
                [cell setupTextFieldView:4];
                //[cell setStreamName:subStreamNameString];
                cell.selectionStyle = UITableViewCellSelectionStyleNone;
            }
        }
    }
    
    
    // RECORDER MODE
    
    
    if ([mode isEqualToString:@"VOICE_RECORDER"]) {
        [cell hideInfoLabel:YES];
        [cell hideTitle:YES];
        [cell hideTitleTextField:NO];
        [cell setupTextFieldView:1];
        [cell hideSwitch:YES];
        [cell setTitle:[recorderSetupArray objectAtIndex:indexPath.row]];
        [cell setStreamName:streamNameString];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        [cell setTextFieldPlaceholder:NSLocalizedString(@"TITLE", nil)];
    }
    
    

	return cell;
    
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    AudioServicesPlaySystemSound(0x450);
    
    [setupTable deselectRowAtIndexPath:[setupTable indexPathForSelectedRow] animated:YES];
    
    if ([mode isEqualToString:@"LISTEN"]) {
        messageViewController = [[MessageView_iPad alloc] initWithNibName:@"MessageView_iPad" bundle:[NSBundle mainBundle]];
        messageViewController.delegate = self;
        
        audioView = [[AudioView_iPad alloc] initWithNibName:@"AudioView_iPad" bundle:[NSBundle mainBundle]];
        audioView.delegate = self;
        audioView.header = header;
        if (indexPath.section == 0) {
            if ([connection.serverList count] > 0) {
                
                connection.selectedStream = indexPath.row;
                [connection connect];
                
                NSNetService* server = [listenLiveStreamsArray objectAtIndex:indexPath.row];
                audioView.streamNameString = [server name];
                // NSLog(@"Selected server: %@",[server name]);
                audioView.mode = @"LISTEN_LIVE";
                audioView.messageViewController = messageViewController;
                audioView.sessionSetupData = sessionSetupData;
                
                // While connecting
                
                needsActivityIndicator = YES;
                listenLiveStreamsArray = [NSMutableArray arrayWithObjects:@"Connecting...", nil];
                [setupTable reloadData];
                
            }
        }
        if (indexPath.section == 1) {
            
            SavedDataView_iPad *savedViewController = [[SavedDataView_iPad alloc] initWithNibName:@"SavedDataView_iPad" bundle:[NSBundle mainBundle]];
            savedViewController.header = [savedDataArray objectAtIndex:indexPath.row];
            
            if (indexPath.row == 0) {
                savedViewController.recordsArray = listenSavedStreamsArray;
            }
            if (indexPath.row == 1) {
                savedViewController.recordsArray = listenSavedRecordsArray;
            }
            
            [appDelegate.detailNav pushViewController:savedViewController animated:YES];
        }
    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        if (indexPath.section == 0) {
            if ([connection.serverList count] > 0) {
                
                NSNetService* server = [listenLiveStreamsArray objectAtIndex:indexPath.row];
                subStreamNameString = [server name];
                audioView.mode = @"TRANSLATE";
                audioView.sessionSetupData = sessionSetupData;
                
                connection.selectedStream = indexPath.row;
                //[connection connect];
                
                [setupTable reloadData];
            }
        }
    }

}




- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - Split view support

- (void)splitViewController: (UISplitViewController*)svc willHideViewController:(UIViewController *)aViewController withBarButtonItem:(UIBarButtonItem*)barButtonItem forPopoverController: (UIPopoverController*)pc {
    /*
    barButtonItem.title = @"Master List";
    NSMutableArray *items = [[self.toolbar items] mutableCopy];
    [items insertObject:barButtonItem atIndex:0];
    [self.toolbar setItems:items animated:YES];
    self.mainPopoverController = pc;
     */
}

// Called when the view is shown again in the split view, invalidating the button and popover controller.
- (void)splitViewController: (UISplitViewController*)svc willShowViewController:(UIViewController *)aViewController invalidatingBarButtonItem:(UIBarButtonItem *)barButtonItem {
    /*
    NSMutableArray *items = [[self.toolbar items] mutableCopy];
    [items removeObjectAtIndex:0];
    [self.toolbar setItems:items animated:YES];
    self.mainPopoverController = nil;
     */
}

// Called when the hidden view controller is about to be displayed in a popover.
- (void)splitViewController:(UISplitViewController*)svc popoverController:(UIPopoverController*)pc willPresentViewController:(UIViewController *)aViewController {
    /*
	// Check to see if the popover presented from the "Tap" UIBarButtonItem is visible.
	if ([self.barButtonItemPopover isPopoverVisible]) {
		// Dismiss the popover.
        [self.barButtonItemPopover dismissPopoverAnimated:YES];
    }
     */
}

- (BOOL)splitViewController:(UISplitViewController *)svc
   shouldHideViewController:(UIViewController *)vc
              inOrientation:(UIInterfaceOrientation)orientation
{
    //return UIInterfaceOrientationIsPortrait(orientation);
    return NO;
}


#pragma mark - Rotation support

- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration {
	/*
    // If the detail popover is presented, dismiss it.
	if (self.detailViewPopover != nil) {
		[self.detailViewPopover dismissPopoverAnimated:YES];
	}
     */
}

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation {
    /*
	// If the last button tapped is not nil, present the popover from that button.
	if (self.lastTappedButton != nil) {
		[self showPopover:self.lastTappedButton];
	}
     */
}

// Ensure that the view controller supports rotation and that the split view can
// therefore show in both portrait and landscape.
//
- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation {
    
    return YES;
}


@end
