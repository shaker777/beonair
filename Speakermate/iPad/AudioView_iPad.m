//
//  AudioView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 25.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "AudioView_iPad.h"


@implementation AudioView_iPad

@synthesize header, mode, streamNameString, subStreamNameString, delegate, messageViewController, messagesCounter, sessionSetupData, testCounter,soundFilePath, audioController, personalHotspotMode, voteViewController, votingActive, recievedAnswersCount;

#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationController.navigationBar.barStyle = UIBarStyleBlackOpaque;
    
    self.navigationItem.title = header;
    //[UIDevice currentDevice].proximityMonitoringEnabled= YES;
    
    
    
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
    self.navigationItem.backBarButtonItem = backButtonItem;
    
    onAirLabel.hidden = YES;
    recLabel.hidden = YES;
    muteLabel.hidden = YES;
    
    muteLabel.text = NSLocalizedString(@"mute", nil);
    
    //if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"LISTEN_LIVE"] || [mode isEqualToString:@"TRANSLATE"])
    //{
    UIBarButtonItem *doneButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
    self.navigationItem.rightBarButtonItem = doneButtonItem;
    //}
    
    if ([mode isEqualToString:@"LISTEN_SAVED"])
    {
        
        UIBarButtonItem *shareButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-share.png"] style:UIBarButtonItemStylePlain target:self action:@selector(share)];
        
        //UIImage *leftButton = [[UIImage imageNamed:@"bar-button-bg-left.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0,0,0,15)];
        //[shareButtonItem setBackgroundImage:leftButton forState:UIControlStateNormal barMetrics:UIBarMetricsDefault];
        self.navigationItem.leftBarButtonItem = shareButtonItem;
        
        if (personalHotspotMode) {
            self.navigationItem.leftBarButtonItem.enabled = NO;
        }
        
        [self registerForNotifications];
        
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        UIBarButtonItem *saveButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-done.png"] style:UIBarButtonItemStyleBordered target:self action:@selector(save)];
        self.navigationItem.rightBarButtonItem = saveButtonItem;
        
        UIBarButtonItem *cancelButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStyleBordered target:self action:@selector(cancel)];
        
        //UIImage *leftButton = [[UIImage imageNamed:@"bar-button-bg-left.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0,0,0,15)];
        //[cancelButtonItem setBackgroundImage:leftButton forState:UIControlStateNormal barMetrics:UIBarMetricsDefault];
        
        self.navigationItem.leftBarButtonItem = cancelButtonItem;
        
    }
    
    seconds = 0;
    progressView.hidden = YES;
    
    UIImage *minImage = [[UIImage imageNamed:@"slider_minimum_white.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
    [progressSlider setMinimumTrackImage:minImage forState:UIControlStateNormal];
    
    // Setup volume view
    
    volumeParentView.backgroundColor = [UIColor clearColor];
    MPVolumeView *myVolumeView =
    [[MPVolumeView alloc] initWithFrame: volumeParentView.bounds];
    [volumeParentView addSubview: myVolumeView];
    myVolumeView.showsRouteButton = NO;
    
    
    // Setup First Level Meter
    
    firstLevelMeterView = [[UIView alloc] initWithFrame:CGRectMake(255+200, 35, 50, 35)];
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        firstLevelMeterView = [[UIView alloc] initWithFrame:CGRectMake(255+200, 35, 50, 14)];
    }
    UIImageView *grayLevel = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 50, 32)];
    grayLevel.image = [UIImage imageNamed:@"LevelMeter-gray.png"];
    grayLevel.alpha = 0.25;
    
    greenLevel1 = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 50, 32)];
    greenLevel1.image = [UIImage imageNamed:@"LevelMeter-green.png"];
    
    [firstLevelMeterView addSubview:grayLevel];
    [firstLevelMeterView addSubview:greenLevel1];
    [self.view addSubview:firstLevelMeterView];
    
    UIImage *_maskingImage = [UIImage imageNamed:@"LevelMeter-mask.png"];
    CALayer *_maskingLayer = [CALayer layer];
    _maskingLayer.frame = firstLevelMeterView.bounds;
    [_maskingLayer setContents:(id)[_maskingImage CGImage]];
    [firstLevelMeterView.layer setMask:_maskingLayer];
    
    
    // Second Level Meter
    if ([mode isEqualToString:@"TRANSLATE"]) {
        secondLevelMeterView = [[UIView alloc] initWithFrame:CGRectMake(255+200, 53, 50, 14)];
        
        UIImageView *secondGrayLevel = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 50, 32)];
        secondGrayLevel.image = [UIImage imageNamed:@"LevelMeter-gray.png"];
        secondGrayLevel.alpha = 0.25;
        
        greenLevel2 = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 50, 32)];
        greenLevel2.image = [UIImage imageNamed:@"LevelMeter-blue.png"];
        
        [secondLevelMeterView addSubview:secondGrayLevel];
        [secondLevelMeterView addSubview:greenLevel2];
        
        [self.view addSubview:secondLevelMeterView];
        
        UIImage *_secondMaskingImage = [UIImage imageNamed:@"LevelMeter-mask.png"];
        CALayer *_secondMaskingLayer = [CALayer layer];
        _secondMaskingLayer.frame = secondLevelMeterView.bounds;
        [_secondMaskingLayer setContents:(id)[_secondMaskingImage CGImage]];
        [secondLevelMeterView.layer setMask:_secondMaskingLayer];
        
        
    }
    
    
    
    
    // Setup action table array
    
    actionArray = [[NSMutableArray alloc] init];
    if ([[sessionSetupData objectForKey:@"allowMessages"] boolValue])
    {
        [actionArray addObject:NSLocalizedString(@"Messages", nil)];
    }
    
    if ([[sessionSetupData objectForKey:@"allowVoting"] boolValue] && [mode isEqualToString:@"SPEAK"])
    {
        [actionArray addObject:NSLocalizedString(@"Voting", nil)];
    }
    
    // Position buttons
    
    micButton.frame = CGRectMake(188, 270+44, 165, 165);
    recordButton.frame = CGRectMake(188, 270, 165, 165);
    
    playButton.frame = CGRectMake(215, 288, 115, 115);
    rewindButton.frame = CGRectMake(120, 300, 85, 85);
    forwardButton.frame = CGRectMake(335, 300, 85, 85);
    
    
    // Init images for buttons
    
    [recordButton setImage:[UIImage imageNamed:@"button_big_record_off.png"] forState:UIControlStateNormal];
    [micButton setImage:[UIImage imageNamed:@"button_big_mic_on.png"] forState:UIControlStateNormal];
    [playButton setImage:[UIImage imageNamed:@"button_mid_play.png"] forState:UIControlStateNormal];
    [rewindButton setImage:[UIImage imageNamed:@"button_small_rewind.png"] forState:UIControlStateNormal];
    [forwardButton setImage:[UIImage imageNamed:@"button_small_fwd.png"] forState:UIControlStateNormal];
    
    
    streamNameLabel.text = streamNameString;
    listenersString = NSLocalizedString(@"listeners", nil);
    
    ////////////////////////////////////////////////////////////////////////////////////
    
    
    if (![mode isEqualToString:@"LISTEN_SAVED"])
    {
        // Audio file path
        
        NSArray *dirPaths = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES);
        NSString *docsDir = [dirPaths objectAtIndex:0];
        
        NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
        [formatter setDateFormat:@"yyyyMMddHHmmss"];
        
        fileName = [NSString stringWithFormat:@"%@__%@_%@",@"Stream",streamNameString,[formatter stringFromDate:[NSDate date]]];
        
        if ([mode isEqualToString:@"VOICE_RECORDER"])
        {
            fileName = [NSString stringWithFormat:@"%@__%@_%@",@"Record",streamNameString,[formatter stringFromDate:[NSDate date]]];
        }
        soundFilePath = [docsDir stringByAppendingPathComponent:fileName];
        
        // Timer for current time display
        
        timerLabel.text = @"00:00:00";
        updateTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(updateSessionTime)userInfo:nil repeats:YES];
        
        
        audioController = [[AudioController alloc]
                           initWithMode:mode withFilePath:soundFilePath
                           withAllowLocalRecord:[[sessionSetupData objectForKey:@"localRecording"] boolValue]
                           withAllowRemoteRecord:[[sessionSetupData objectForKey:@"allowRecording"] boolValue]];
        audioController.audioControllerDelegate = self;
        
        [self registerForAudioObjectNotifications];

        
        // Timer for level meter
        
        timerForLevelMeter = [NSTimer scheduledTimerWithTimeInterval:0.02
                                                              target:self
                                                            selector:@selector(updateLevelMeter)
                                                            userInfo:audioController
                                                             repeats: YES];
        
    }
    
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        
        micButton.hidden = YES;
        playButton.hidden = YES;
        recordButton.hidden = ![[sessionSetupData objectForKey:@"allowRecording"] boolValue];
        rewindButton.hidden = YES;
        forwardButton.hidden = YES;
        
        screenIcon.hidden = YES;
        
        infoLabelString = NSLocalizedString(@"Connected", nil);
        infoLabel.text = infoLabelString;
        
        actionTable.hidden = NO;
        
        screenIcon.image = [UIImage imageNamed:@"icon_online.png"];;
        if ([[sessionSetupData objectForKey:@"allowRecording"] boolValue]) {
            screenIcon.image = nil;
        }
        
        
        // Reposition buttons
        if ([actionArray count] == 1) {
            recordButton.frame = CGRectMake(188, 270, 165, 165);
        }
    }
    
    
    if ([mode isEqualToString:@"LISTEN_SAVED"]) {
        
        audioPlayer = [[AudioPlayer alloc] initWithFilePath:soundFilePath];
        audioPlayer.audioPlayerDelegate = self;
        
        isPlay = NO;
        screenIcon.image = nil;
        
        micButton.hidden = YES;
        playButton.hidden = NO;
        recordButton.hidden = YES;
        
        actionTable.hidden = YES;
        rewindButton.hidden = NO;
        forwardButton.hidden = NO;
        progressView.hidden = NO;
        
        
        timerLabel.text = [self formatTime:(int)audioPlayer.player.currentTime];
        infoLabel.text = [self formatTime:(int)audioPlayer.player.duration];
        
        progressSlider.value = audioPlayer.player.currentTime;
        progressSlider.maximumValue = audioPlayer.player.duration;
        progressSlider.minimumValue = 0.0;
        
    }
    
    if ([mode isEqualToString:@"SPEAK"]) {
        
        // Mute volume
        [audioController muteVolume];
        [muteButton setImage:[UIImage imageNamed:@"volume_off.png"] forState:UIControlStateNormal];
        muteLabel.hidden = NO;
        
        votingActive = NO;
        recievedAnswersCount = 0;
        
        screenIcon.image = [UIImage imageNamed:@"icon_mic_on.png"];
        
        micButton.hidden = NO;
        playButton.hidden = YES;
        recordButton.hidden = YES;
        rewindButton.hidden = YES;
        forwardButton.hidden = YES;
        
        actionTable.hidden = NO;
        progressSlider.hidden = YES;
        progressSliderBG.hidden = YES;
        
        infoLabelString= [NSString stringWithFormat:@"%@: %i", listenersString, 0];
        infoLabel.text = infoLabelString;
        messagesArray = [[NSMutableArray alloc] init];
        
        
        onAirLabel.hidden = NO;
        [self getOnAirStatus];
        checkOnAirTimer = [NSTimer scheduledTimerWithTimeInterval:3 target:self selector:@selector(getOnAirStatus)userInfo:nil repeats:YES];
    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        
        micButton.hidden = NO;
        playButton.hidden = YES;
        recordButton.hidden = YES;
        rewindButton.hidden = YES;
        forwardButton.hidden = YES;
        
        actionTable.hidden = YES;
        progressSlider.hidden = YES;
        progressSliderBG.hidden = YES;
        
        infoLabelString = subStreamNameString;
        infoLabel.text = infoLabelString;
        
        micButton.frame = CGRectMake(188, 270, 165, 165);
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        // Mute volume
        [audioController muteVolume];
        [muteButton setImage:[UIImage imageNamed:@"volume_off.png"] forState:UIControlStateNormal];
        muteLabel.hidden = NO;
        
        screenIcon.image = [UIImage imageNamed:@"icon_mic_on.png"];
        micButton.frame = CGRectMake(188, 270, 165, 165);
        
        micButton.hidden = NO;
        playButton.hidden = YES;
        recordButton.hidden = YES;
        rewindButton.hidden = YES;
        forwardButton.hidden = YES;
        
        actionTable.hidden = YES;
        progressSlider.hidden = YES;
        progressSliderBG.hidden = YES;
        
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc]init];
        [dateFormatter setDateStyle:NSDateFormatterLongStyle];
        NSDate *date =[NSDate date];
        NSString *formattedDateString = [dateFormatter stringFromDate:date];
        infoLabelString = [NSString stringWithFormat:@"%@",formattedDateString];;
        infoLabel.text = infoLabelString;
        
        [micButton setImage:[UIImage imageNamed:@"button_big_mic_on.png"] forState:UIControlStateNormal];
    }
    
    [self checkInputDevice];
    
}

- (void) viewWillAppear:(BOOL)animated
{
    [actionTable reloadData];
}

- (void) viewDidAppear: (BOOL) animated {
    
    [super viewDidAppear: animated];
    [[UIApplication sharedApplication] beginReceivingRemoteControlEvents];
    [self becomeFirstResponder];
}

- (BOOL) canBecomeFirstResponder {
    return YES;
}

#pragma mark -
#pragma mark METHODS

- (void) getOnAirStatus
{
    [self.delegate getOnAirStatus];
}
- (void) setOnAirStatus:(BOOL) status
{
    if (status) {
        onAirLabel.text = @"";
        //onAirLabel.textColor = [UIColor greenColor];
    }
    else {
        onAirLabel.text = NSLocalizedString(@"offline", nil);
        onAirLabel.textColor = [UIColor redColor];
    }
}


- (IBAction) muteVolume
{
    AudioServicesPlaySystemSound(0x450);
    if (![mode isEqualToString:@"LISTEN_SAVED"]) {
        [audioController muteVolume];
        if (audioController.mute) {
            [muteButton setImage:[UIImage imageNamed:@"volume_off.png"] forState:UIControlStateNormal];
            muteLabel.hidden = NO;
        }
        else {
            [muteButton setImage:[UIImage imageNamed:@"volume_on.png"] forState:UIControlStateNormal];
            muteLabel.hidden = YES;
        }
    }
    else {
        [audioPlayer muteVolume];
        if (audioPlayer.mute) {
            [muteButton setImage:[UIImage imageNamed:@"volume_off.png"] forState:UIControlStateNormal];
            muteLabel.hidden = NO;
        }
        else {
            [muteButton setImage:[UIImage imageNamed:@"volume_on.png"] forState:UIControlStateNormal];
            muteLabel.hidden = YES;
        }
    }
    
}



- (BOOL)disablesAutomaticKeyboardDismissal {
    return NO;
}

- (void)messagesDismissPopover
{
    [messagesViewPopover dismissPopoverAnimated:YES];
}

-(void) checkInputDevice
{
    if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"TRANSLATE"] || [mode isEqualToString:@"VOICE_RECORDER"]) {
        if(audioController.inputDeviceIsAvailable == NO) {
            infoLabel.text = NSLocalizedString(@"Mic is not available", nil);
            infoLabel.textColor = [UIColor colorWithRed:1 green:0 blue:0 alpha:1];
            [micButton setImage:[UIImage imageNamed:@"button_big_mic_on.png"] forState:UIControlStateNormal];
            micButton.enabled = NO;
            screenIcon.image = [UIImage imageNamed:@"icon_mic_off.png"];
            if ([mode isEqualToString:@"VOICE_RECORDER"])
            {
                self.navigationItem.rightBarButtonItem.enabled = NO;
            }
        }
        else
        {
            infoLabel.text = infoLabelString;
            infoLabel.textColor = [UIColor colorWithRed:1 green:1 blue:1 alpha:1];
            micButton.enabled = YES;
            //screenIcon.image = [UIImage imageNamed:@"icon_mic_on.png"];
            if ([mode isEqualToString:@"VOICE_RECORDER"])
            {
                self.navigationItem.rightBarButtonItem.enabled = YES;
            }
        }
        
    }
    
}

-(NSString *) formatTime:(NSUInteger) sec
{
    int null = 0;
    NSUInteger h = sec / 3600;
    NSUInteger m = (sec / 60) % 60;
    NSUInteger s = sec % 60;
    
    NSString *formattedTime;
    
    formattedTime = [NSString stringWithFormat:@"%u:%02u:%02u", h, m, s];
    if (h<10) {
        formattedTime = [NSString stringWithFormat:@"%i%u:%02u:%02u", null, h, m, s];
    }
    return formattedTime;
}

#pragma mark SPEAK methods

-(void) updateSessionTime
{
    seconds = seconds + 1;
    timerLabel.text = [self formatTime:seconds];
}

-(void) updateLevelMeter
{
    
    //float level;
    float level1 = audioController.decibels;
    float level2 = audioController.decibels2;
    // printf("Cureent level: %f\n", level);
    greenLevel1.frame = CGRectMake(0, 0, 50*level1, 32);
    greenLevel2.frame = CGRectMake(0, 0, 50*level2, 32);
    
}

- (IBAction) speak:(UIButton*)sender
{
    if (self.audioController.isPlaying) {
        
        [self.audioController stop];
        [updateTimer invalidate];
        /*
         if ([mode isEqualToString:@"VOICE_RECORDER"])
         {
         [updateTimer invalidate];
         }
         */
        [micButton setImage:[UIImage imageNamed:@"button_big_mic_off.png"] forState:UIControlStateNormal];
        screenIcon.image = [UIImage imageNamed:@"icon_mic_off.png"];
        
        
    }
    else
    {
        
        [self.audioController start];
        updateTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(updateSessionTime)userInfo:nil repeats:YES];
        /*
         if ([mode isEqualToString:@"VOICE_RECORDER"])
         {
         updateTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(updateSessionTime)userInfo:nil repeats:YES];
         }
         */
        [micButton setImage:[UIImage imageNamed:@"button_big_mic_on.png"] forState:UIControlStateNormal];
        screenIcon.image = [UIImage imageNamed:@"icon_mic_on.png"];
        
    }
}

// Handle a change in playback state that resulted from an audio session interruption or end of interruption
- (void) handlePlaybackStateChanged: (id) notification {
    if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"VOICE_RECORDER"] || [mode isEqualToString:@"TRANSLATE"]) {
        [self speak: nil];
    }
    if ([mode isEqualToString:@"LISTEN_SAVED"]) {
        [self play: nil];
    }
    
}

// Respond to remote control events
- (void) remoteControlReceivedWithEvent: (UIEvent *) receivedEvent {
    
    if (receivedEvent.type == UIEventTypeRemoteControl) {
        
        switch (receivedEvent.subtype) {
                
            case UIEventSubtypeRemoteControlTogglePlayPause:
                if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"VOICE_RECORDER"]) {
                    [self speak: nil];
                }
                if ([mode isEqualToString:@"LISTEN_SAVED"]) {
                    [self play: nil];
                }
                break;
                
            default:
                break;
        }
    }
}

- (void) registerForAudioObjectNotifications {
    NSNotificationCenter *notificationCenter = [NSNotificationCenter defaultCenter];
    [notificationCenter addObserver: self
                           selector: @selector (handlePlaybackStateChanged:)
                               name: @"PlaybackStateDidChangeNotification"
                             object: self.audioController];
    
    [notificationCenter addObserver: self
                           selector: @selector (checkInputDevice)
                               name: @"inputDeviceIsAvailableNotification"
                             object: self.audioController];
}



- (void) done
{
    
    //[UIDevice currentDevice].proximityMonitoringEnabled= NO;
    
    if ([mode isEqualToString:@"LISTEN_SAVED"]) {
        [audioPlayer stop];
        [audioPlayer.playerTimer invalidate];
        audioPlayer.playerTimer = nil;
        [audioPlayer closeAudioSession];
        [self unregisterForNotifications];
        //audioPlayer = nil;
    }
    
    //if ([mode isEqualToString:@"SPEAK"])
    else
    {
        
        [audioController closeAudioSession];
        // Stop timer
        [timerForLevelMeter invalidate];
        timerForLevelMeter = nil;
        
        [checkOnAirTimer invalidate];
        
        if ([[sessionSetupData objectForKey:@"localRecording"] boolValue] || [[sessionSetupData objectForKey:@"allowRecording"] boolValue])
        {
            // Append duration info to filename
            NSString *fullFilePath = soundFilePath;
            NSString *fullNewFilePath = [NSString stringWithFormat:@"%@-%d.wav", soundFilePath, audioController.fileDuration];
            
            NSFileManager *fileManager = [NSFileManager defaultManager];
            [fileManager moveItemAtPath:fullFilePath toPath:fullNewFilePath error:nil];
            if (audioController.fileDuration == 0) {
                [fileManager removeItemAtPath:fullNewFilePath error:nil];
            }
        }
        audioController = nil;
    }
    AudioServicesPlaySystemSound(0x450);
	[self.delegate audioViewController:self didAudio:YES];
    
}

#pragma mark LISTEN_LIVE methods

- (IBAction) record:(UIButton*)sender
{
    if (self.audioController.isRecording) {
        
        //[self.audioController stop];
        self.audioController.isRecording = NO;
        
        [recordButton setImage:[UIImage imageNamed:@"button_big_record_off.png"] forState:UIControlStateNormal];
        screenIcon.image = [UIImage imageNamed:@"icon_pause.png"];
        
        recLabel.hidden = YES;
    }
    else
    {
        
        //[self.audioController start];
        self.audioController.isRecording = YES;
        
        [recordButton setImage:[UIImage imageNamed:@"button_big_record_on.png"] forState:UIControlStateNormal];
        screenIcon.image = [UIImage imageNamed:@"icon_record.png"];
        
        recLabel.hidden = NO;
    }
    
}

#pragma mark LISTEN_SAVED methods

- (IBAction) play:(UIButton*)sender
{
    if(audioPlayer.player.isPlaying == NO)
    {
        [audioPlayer play];
        screenIcon.image = [UIImage imageNamed:@"icon_play.png"];
        [playButton setImage:[UIImage imageNamed:@"button_mid_pause.png"] forState:UIControlStateNormal];
        isPlay = YES;
    }
    else {
        [audioPlayer pause];
        screenIcon.image = [UIImage imageNamed:@"icon_pause.png"];
        [playButton setImage:[UIImage imageNamed:@"button_mid_play.png"] forState:UIControlStateNormal];
        isPlay = NO;
    }
}


- (IBAction) rewindPressed:(UIButton*)sender
{
    [audioPlayer rewindPressed];
    screenIcon.image = [UIImage imageNamed:@"icon_rew.png"];
}
- (IBAction) rewindReleased:(UIButton*)sender
{
    [audioPlayer rewindReleased];
    if(isPlay == YES)
    {
        screenIcon.image = [UIImage imageNamed:@"icon_play.png"];
    }
    if(isPlay == NO)
    {
        screenIcon.image = [UIImage imageNamed:@"icon_pause.png"];
    }
}
- (IBAction) forwardPressed:(UIButton*)sender
{
    [audioPlayer forwardPressed];
    screenIcon.image = [UIImage imageNamed:@"icon_ffd.png"];
}
- (IBAction) forwardReleased:(UIButton*)sender
{
    [audioPlayer forwardReleased];
    if(isPlay == YES)
    {
        screenIcon.image = [UIImage imageNamed:@"icon_play.png"];
    }
    if(isPlay == NO)
    {
        screenIcon.image = [UIImage imageNamed:@"icon_pause.png"];
    }
}

- (IBAction)progressSliderMoved:(UISlider*)sender
{
    [audioPlayer adjustProgress:[sender value]];
}

- (void) updateButton
{
    
    if(audioPlayer.player.isPlaying == YES)
    {
        [playButton setImage:[UIImage imageNamed:@"button_mid_pause.png"] forState:UIControlStateNormal];
        screenIcon.image = [UIImage imageNamed:@"icon_play.png"];
    }
    else {
        [playButton setImage:[UIImage imageNamed:@"button_mid_play.png"] forState:UIControlStateNormal];
        if (audioPlayer.player.currentTime == 0) {
            screenIcon.image = nil;
        }
        else {
            screenIcon.image = [UIImage imageNamed:@"icon_pause.png"];
        }
    }
}

- (void) updateCurrentTime:(NSTimeInterval)currTime
{
    if ([mode isEqualToString:@"LISTEN_SAVED"]) {
        timerLabel.text = [self formatTime:(int)currTime];
        progressSlider.value = currTime;
    }
}


- (void) updateCurrentLevelforPlayer:(float)currLevel
{
    greenLevel1.frame = CGRectMake(0, 0, 50*((currLevel+0.1)*1.5), 32);
}

- (void) share
{    
    AudioServicesPlaySystemSound(0x450);
    
    sharing = [[Sharing alloc]  init];
    sharing.broadcastTitleString = streamNameString;
    sharing.soundFilePath = soundFilePath;
    
    UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:NSLocalizedString(@"Export audio", nil)
                                                             delegate:self
                                                    cancelButtonTitle:NSLocalizedString(@"Cancel", nil)
                                               destructiveButtonTitle:nil
                                                    otherButtonTitles:NSLocalizedString(@"Send by mail",nil),
                                                                      NSLocalizedString(@"Upload to Dropbox",nil), nil];
	actionSheet.actionSheetStyle = UIActionSheetStyleBlackTranslucent;
    CGRect buttonFrame = CGRectMake(25, -10, 1, 1);
    [actionSheet showFromRect: buttonFrame inView: self.view animated: YES];
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
    if (buttonIndex == 0) {
        [self checkMailClient];
    }
    else if (buttonIndex == 1) {
        [self uploadToDropbox];
    }}


#pragma mark MAIL methods

-(void) checkMailClient
{
    Class mailClass = (NSClassFromString(@"MFMailComposeViewController"));
    if (mailClass != nil){
        if ([mailClass canSendMail])
        {
            [self displayComposerSheet];
        }
        else
        {
            [self launchMailAppOnDevice];
        }
    }
}

-(void)displayComposerSheet
{
    MFMailComposeViewController *picker = [[MFMailComposeViewController alloc] init];
    picker.mailComposeDelegate = self;
    picker.modalPresentationStyle = UIModalPresentationFormSheet;
    picker.navigationBar.barStyle = UIBarStyleBlack;
    
    // Set up recipients
    [picker setToRecipients:nil];
    [picker setCcRecipients:nil];
    [picker setBccRecipients:nil];
    
    // Set subject
    [picker setSubject:[sharing setMailSubject:SHARE_DATA_AUDIO]];
    
    // Set attachment
    NSURL *fileURL = [[NSURL alloc] initFileURLWithPath:soundFilePath];
    NSData *dataToSend = [[NSData alloc] initWithContentsOfURL:fileURL];
    [picker addAttachmentData:dataToSend mimeType:@"audio/wav" fileName:[NSString stringWithFormat:@"%@.wav", streamNameString]];
    
    // Set body text
    NSUInteger fileSize = [dataToSend length];
    [picker setMessageBody:[sharing setMailBody:SHARE_DATA_AUDIO withAttachmentFileSize:fileSize] isHTML:YES];
	
    [self presentModalViewController:picker animated:YES];
}



- (void)mailComposeController:(MFMailComposeViewController*)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError*)error
{
	[self dismissModalViewControllerAnimated:YES];
}

-(void)launchMailAppOnDevice
{
    NSString *recipients = @"mailto:my@mail.com&subject=";
    NSString *bodytext = [sharing setMailSubject:SHARE_DATA_AUDIO];
    NSString *body = [NSString stringWithFormat:@"&body=%@",bodytext];
    NSString *email = [NSString stringWithFormat:@"%@%@%@", recipients,bodytext, body];
    email = [email stringByAddingPercentEscapesUsingEncoding:NSUTF8StringEncoding];
    [[UIApplication sharedApplication] openURL:[NSURL URLWithString:email]];
}

#pragma mark DROPBOX methods

- (void) registerForNotifications {
    [[NSNotificationCenter defaultCenter] addObserver: self
                                             selector: @selector (refreshDropboxInfo)
                                                 name: @"dropboxConnectedNotification"
                                               object: nil];
    
}

-(void) refreshDropboxInfo
{
    if ([[DBSession sharedSession] isLinked]) {
        [[self restClient] loadAccountInfo];
        [self uploadFile];
    }
}

- (void)uploadToDropbox {
    if (![[DBSession sharedSession] isLinked]) {
        [[DBSession sharedSession] linkFromController:self];
    }
    else
    {
        [self uploadFile];
    }
}

-(void) uploadFile
{
    NSString *localPath = soundFilePath;
    NSString *filename = soundFilePath.lastPathComponent;
    NSString *destDir = @"/";
    [[self restClient] uploadFile:filename toPath:destDir withParentRev:nil fromPath:localPath];
    
    hud = [MBProgressHUD showHUDAddedTo:self.navigationController.view animated:YES];
    hud.labelText = NSLocalizedString(@"Uploading...", nil);
}

- (DBRestClient *)restClient {
    if (!restClient) {
        restClient =
        [[DBRestClient alloc] initWithSession:[DBSession sharedSession]];
        restClient.delegate = self;
    }
    return restClient;
}

- (void)restClient:(DBRestClient*)client uploadedFile:(NSString*)destPath
              from:(NSString*)srcPath metadata:(DBMetadata*)metadata {
    
    //NSLog(@"File uploaded successfully to path: %@", metadata.path);
    
    hud.labelText = NSLocalizedString(@"File uploaded successfully", nil);
    hud.customView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"checkmark.png"]];
    hud.mode = MBProgressHUDModeCustomView;
    
    [self performSelector:@selector(hideHud) withObject:nil afterDelay:3];
}

- (void)restClient:(DBRestClient*)client uploadFileFailedWithError:(NSError*)error {
    //NSLog(@"File upload failed with error - %@", error);
    hud.labelText = NSLocalizedString(@"File upload failed",nil);
    
    [self performSelector:@selector(hideHud) withObject:nil afterDelay:3];
}

-(void) hideHud
{
    [MBProgressHUD hideHUDForView:self.navigationController.view animated:YES];
    hud = nil;
}

- (void)restClient:(DBRestClient*)client loadedAccountInfo:(DBAccountInfo*)info
{
    //NSLog(@"UserID: %@", [info displayName]);
    
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"dropboxConnected"];
    [[NSUserDefaults standardUserDefaults] setObject:[info displayName] forKey:@"dropboxUser"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)restClient:(DBRestClient*)client loadAccountInfoFailedWithError:(NSError*)error
{
    NSLog(@"loadAccountInfoFailedWithError: %@", error);
}



#pragma mark VOICE_RECORDER methods

- (void) save
{
    
    //[UIDevice currentDevice].proximityMonitoringEnabled= NO;
    
    [audioController closeAudioSession];
    // Stop timer
    [timerForLevelMeter invalidate];
    timerForLevelMeter = nil;
    
    // Append duration info to filename
    NSString *fullFilePath = soundFilePath;
    NSString *fullNewFilePath = [NSString stringWithFormat:@"%@-%d.wav", soundFilePath, audioController.fileDuration];;
    
    NSFileManager *fileManager = [NSFileManager defaultManager];
    [fileManager moveItemAtPath:fullFilePath toPath:fullNewFilePath error:nil];
    AudioServicesPlaySystemSound(0x450);
    [self.delegate audioViewController:self didAudio:YES];
    
    
}

- (void) cancel
{
    
    //[UIDevice currentDevice].proximityMonitoringEnabled= NO;
    
    [audioController closeAudioSession];
    // Stop timer
    [timerForLevelMeter invalidate];
    timerForLevelMeter = nil;
    
    NSFileManager *fileManager = [NSFileManager defaultManager];
    //if (![fileManager fileExistsAtPath: soundFilePath]) {
    [fileManager removeItemAtPath:soundFilePath error:nil];
    //}
    AudioServicesPlaySystemSound(0x450);
    [self.delegate audioViewController:self didAudio:YES];
}



#pragma mark NETWORK methods


- (void) sendUDP:(NSData *)aData
{
    [self.delegate sendUdpData:aData];
}

- (void)recieveUdpData:(NSData *) audioData
{
    [self.audioController recieveAudioData:audioData];
}


- (void) numberOfListeners: (NSInteger) count
{
    infoLabel.text = [NSString stringWithFormat:@"%@: %i", listenersString,count];
    numberOfListenersCount = count;
}


- (void) connectionStatus:(BOOL) status
{
    
    if (status) {
        infoLabel.text = NSLocalizedString(@"Connected", nil);
        infoLabel.textColor = [UIColor whiteColor];
        if ([mode isEqualToString:@"TRANSLATE"]) {
            infoLabel.text = subStreamNameString;
            infoLabel.textColor = [UIColor whiteColor];
        }
    }
    else {
        infoLabel.text = NSLocalizedString(@"Disconnected", nil);
        infoLabel.textColor = [UIColor redColor];
    }
}

- (void)updateMessages:(NSDictionary *) newMessage
{
    [messagesArray addObject:newMessage];
    
    messagesCounter= [messagesArray count];
    [actionTable reloadData];
    
    messageViewController.messagesArray = messagesArray;
    [messageViewController updateMessagesList];
}

- (void)updateTable
{
    [actionTable reloadData];
}




#pragma mark -
#pragma mark TABLE

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [actionArray count] ;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *MyIdentifier = @"MyIdentifier";
    CellAction *cell = (CellAction *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellAction" owner:self options:nil];
        cell = cellAction;
    }
    
    NSString *messagesCounterString = [NSString stringWithFormat:@"%i", messagesCounter];
    NSString *messagesString = [actionArray objectAtIndex:indexPath.row];
    
    [cell setTitle:messagesString];
    
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        [cell hideCounter:YES];
    }
    
    if ([mode isEqualToString:@"SPEAK"]) {
        [cell hideCounter:YES];
        if (messagesCounter >0) {
            [cell hideCounter:NO];
        }
        [cell setCounter:messagesCounterString];
        if (indexPath.row == 1 || ([[sessionSetupData objectForKey:@"allowVoting"] boolValue] && ![[sessionSetupData objectForKey:@"allowMessages"] boolValue])) {
            [cell hideCounter:YES];
            if (votingActive) {
                [cell hideCounter:NO];
            }
            
            NSString *counterString = [NSString stringWithFormat:@"%i/%i", recievedAnswersCount, numberOfListenersCount];
            [cell setCounter:counterString];
        }

    }
    
    
    
    
    
    // Configure the cell...
	cell.backgroundView = [[UIImageView alloc] init];
	cell.selectedBackgroundView = [[UIImageView alloc] init];
	
	UIImage *rowBackground;
	UIImage *selectionBackground;
	
    rowBackground = [UIImage imageNamed:@"bg_action_cell.png"];
    selectionBackground = [UIImage imageNamed:@"bg_slider.png"];
    
	((UIImageView *)cell.backgroundView).image = rowBackground;
	((UIImageView *)cell.selectedBackgroundView).image = selectionBackground;
    
	return cell;
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    [actionTable deselectRowAtIndexPath:[actionTable indexPathForSelectedRow] animated:YES];
    
    
    if ([mode isEqualToString:@"SPEAK"])
    {
        voteViewController.broadcastTitleString = streamNameString;
        if ([actionArray count] == 1) {
            if ([[sessionSetupData objectForKey:@"allowVoting"] boolValue])
            {
                [self setupVotePOPView];
            }
            else
            {
                [self setupMessagesPOPView];
            }
        }
        if ([actionArray count] == 2) {
            if (indexPath.row == 0) {
                [self setupMessagesPOPView];
            }
            if (indexPath.row == 1) {
                [self setupVotePOPView];
            }
        }
    }
    
    else
    {
        [self setupMessagesPOPView];
    }
}

-(void) setupMessagesPOPView
{
    messageViewController.mode = mode;
    UINavigationController *navbar = [[UINavigationController alloc]  initWithRootViewController:messageViewController];
    messagesViewPopover = [[UIPopoverController alloc] initWithContentViewController:navbar];
    CGSize size = CGSizeMake(320, 276);
    if ([mode isEqualToString:@"SPEAK"]) {
        size = CGSizeMake(320, 420+44);
    }
    
    messagesViewPopover.popoverContentSize = size;
    messagesViewPopover.delegate = self;
    CGRect displayFrom = CGRectMake(460, 22, 1, 1);
    
    if (messagesViewPopover.popoverVisible == NO) {
        [messagesViewPopover presentPopoverFromRect:displayFrom inView:actionTable permittedArrowDirections:UIPopoverArrowDirectionRight animated:YES];
    }
    else
    {
        [messagesViewPopover dismissPopoverAnimated:YES];
    }

}

-(void) setupVotePOPView
{
    UINavigationController *voteNavbar = [[UINavigationController alloc]  initWithRootViewController:voteViewController];
    [voteNavbar.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    
    voteViewPopover = [[UIPopoverController alloc] initWithContentViewController:voteNavbar];
    CGSize   size = CGSizeMake(320, 420+44);
    voteViewPopover.popoverContentSize = size;
    voteViewPopover.delegate = self;
    CGRect displayFrom = CGRectMake(460, 66, 1, 1);
    
    if (voteViewPopover.popoverVisible == NO) {
        [voteViewPopover presentPopoverFromRect:displayFrom inView:actionTable permittedArrowDirections:UIPopoverArrowDirectionRight animated:YES];
    }
    else
    {
        [voteViewPopover dismissPopoverAnimated:YES];
    }

}

#pragma mark -
#pragma mark OTHER

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
	return YES;
}

- (void)didRotateFromInterfaceOrientation:(UIInterfaceOrientation)fromInterfaceOrientation
{
    if (messagesViewPopover.popoverVisible == YES) {
        //[messagesViewPopover dismissPopoverAnimated:YES];
        CGRect displayFrom = CGRectMake(460, 22, 1, 1);
        [messagesViewPopover presentPopoverFromRect:displayFrom inView:actionTable permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
        [messageViewController repositionView];
    }
    
    if (voteViewPopover.popoverVisible == YES) {
        //[messagesViewPopover dismissPopoverAnimated:YES];
        CGRect displayFrom = CGRectMake(460, 22, 1, 1);
        [voteViewPopover presentPopoverFromRect:displayFrom inView:actionTable permittedArrowDirections:UIPopoverArrowDirectionAny animated:YES];
    }
}

- (void) didReceiveMemoryWarning {
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
    // Release any cached data, images, etc that aren't in use.
}


- (void) viewWillDisppear: (BOOL) animated {
    
    [[UIApplication sharedApplication] endReceivingRemoteControlEvents];
    [self resignFirstResponder];
    
    [super viewWillDisappear: animated];
}

- (void) unregisterForAudioObjectNotifications {
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: @"PlaybackStateDidChangeNotification"
                                                  object: audioController];
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: @"inputDeviceIsAvailableNotification"
                                                  object: audioController];
    
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: @"BeginInterruptionNotification"
                                                  object: nil];
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: @"EndInterruptionNotification"
                                                  object: nil];
}

- (void) unregisterForNotifications {
    
    [[NSNotificationCenter defaultCenter] removeObserver: self
                                                    name: @"dropboxConnectedNotification"
                                                  object: nil];
}

- (void)viewDidUnload
{
   // printf("Kill!");
    
    [super viewDidUnload];
    //sessionSetupData = nil;
    
    [self unregisterForAudioObjectNotifications];
    audioController = nil;
    
    [self unregisterForNotifications];
    
    //[UIDevice currentDevice].proximityMonitoringEnabled= NO;
    
}


@end
