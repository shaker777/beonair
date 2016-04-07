//
//  SecondView_iPhone.m
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "SecondView_iPhone.h"
//#import "AudioController.h"
#define IS_IPHONE5 (([[UIScreen mainScreen] bounds].size.height-568)?NO:YES)
#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]

@implementation SecondView_iPhone
@synthesize header,
            mode,
            streamNameString,
            subStreamNameString,
            delegate,
            messageViewController,
            messagesCounter,
            sessionSetupData,
            soundFilePath,
            audioController,
            personalHotspotMode,
            voteViewController,
            votingActive,
            recievedAnswersCount;

#pragma mark -
#pragma mark LOAD

- (void)viewDidLoad
{
    [super viewDidLoad];
    //self.navigationController.navigationBar.barStyle = UIBarStyleBlackOpaque;
    
    self.navigationItem.title = header;
    //[UIDevice currentDevice].proximityMonitoringEnabled= YES;
   /*
#ifdef CORPORATE
    streamNameLabel.textColor = [UIColor colorWithHue:0.55 saturation:0.9 brightness:1.0 alpha:1.0];
#endif
    
#ifdef CLIENT
    streamNameLabel.textColor = [UIColor colorWithHue:0.55 saturation:0.9 brightness:1.0 alpha:1.0];
#endif
    */
    //streamNameLabel.textColor = [UIColor colorWithHue:0.4 saturation:0.9 brightness:1.0 alpha:1.0];
    
    if (IS_NOT_IOS7){
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
    self.navigationItem.backBarButtonItem = backButtonItem;
    }
    UIBarButtonItem *doneButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
    self.navigationItem.rightBarButtonItem = doneButtonItem;
  
    onAirLabel.hidden = YES;
    recLabel.hidden = YES;
    muteLabel.hidden = YES;
    
    muteLabel.text = SMLocalizedString(@"mute", nil);
    
    //bigButtonBg.hidden = YES;

    if ([mode isEqualToString:@"LISTEN_SAVED"])
    {
        
        UIBarButtonItem *shareButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-share.png"] style:UIBarButtonItemStylePlain target:self action:@selector(share)];
        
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
        
        //UIBarButtonItem *cancelButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStyleBordered target:self action:@selector(cancel)];
        
        //self.navigationItem.leftBarButtonItem = cancelButtonItem;
        
        //bigButtonBg.hidden = NO;
        
    }
    
    
    seconds = 0;
    progressView.hidden = YES;
    
   // UIImage *minImage = [[UIImage imageNamed:@"slider_minimum.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
   // [progressSlider setMinimumTrackImage:minImage forState:UIControlStateNormal];
    
    //UIImage *maxImage = [[UIImage imageNamed:@"slider_maximum.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
    //[progressSlider setMaximumTrackImage:maxImage forState:UIControlStateNormal];
    
    // Setup volume view
    
    volumeParentView.backgroundColor = [UIColor clearColor];
    MPVolumeView *myVolumeView =
    [[MPVolumeView alloc] initWithFrame: volumeParentView.bounds];
    if (myVolumeView) {
        if (IS_IOS7_AND_UP) {
            [myVolumeView setVolumeThumbImage:[UIImage imageNamed:@"thumb.png"] forState:UIControlStateNormal];
        }
    }
    [volumeParentView addSubview: myVolumeView];
    myVolumeView.showsRouteButton = NO;
    
    
    
    // Setup action table array
    
    actionArray = [[NSMutableArray alloc] init];
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        [actionArray addObject:SMLocalizedString(@"Messages", nil)];
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        [actionArray addObject:SMLocalizedString(@"Messages", nil)];
        [actionArray addObject:SMLocalizedString(@"Voting", nil)];
    }
    
    
    
    // Init images for buttons
    
    //[micButton setImage:[UIImage imageNamed:@"button_big_mic_on.png"] forState:UIControlStateNormal];
    [playButton setImage:[UIImage imageNamed:@"button_mid_play.png"] forState:UIControlStateNormal];
    [rewindButton setImage:[UIImage imageNamed:@"button_small_rewind.png"] forState:UIControlStateNormal];
    [forwardButton setImage:[UIImage imageNamed:@"button_small_fwd.png"] forState:UIControlStateNormal];
    
        
    streamNameLabel.text = streamNameString;
    listenersString = SMLocalizedString(@"listeners", nil);
    
    [micButton setTitle:SMLocalizedString(@"ON AIR", nil) forState:UIControlStateNormal];
    micButton.titleLabel.shadowOffset = CGSizeMake (0,0);
    micButton.titleLabel.shadowColor = [UIColor blackColor];
    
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
        //streamNameLabel.textColor = [UIColor colorWithHue:0.55 saturation:0.9 brightness:1.0 alpha:1.0];
        [self showWifiStatus];
        onAirLabel.hidden = NO;
        [self getOnAirStatus];
        checkOnAirTimer = [NSTimer scheduledTimerWithTimeInterval:3 target:self selector:@selector(getOnAirStatus)userInfo:nil repeats:YES];
        
        //actionTable.frame = CGRectMake(0, 145, 320, 40);
        
        micButton.hidden = YES;
        
        playButton.hidden = YES;
        rewindButton.hidden = YES;
        forwardButton.hidden = YES;
        
        screenIcon.hidden = YES;

        infoLabelString = SMLocalizedString(@"Connected", nil);
        infoLabel.text = infoLabelString;
        
        actionTable.hidden = NO;
        
        screenIcon.image = [UIImage imageNamed:@"icon_online.png"];;
        if ([[sessionSetupData objectForKey:@"localRecording"] boolValue] && [[sessionSetupData objectForKey:@"allowRecording"] boolValue]) {
            //screenIcon.image = nil;
            [self record];
        }
        
        if ([[sessionSetupData objectForKey:@"localRecording"] boolValue] && [[sessionSetupData objectForKey:@"allowRecording"] boolValue] == NO) {
            CustomAlertView *forbiddenAlert = [[CustomAlertView alloc] initWithTitle:SMLocalizedString(@"Recording is forbidden", nil)
                                                                             message:nil
                                                                            delegate:self
                                                                   cancelButtonTitle:@"Ok"
                                                                   otherButtonTitles:nil];
            [forbiddenAlert show];
            
        }
        
        
        [self performSelector:@selector(beginAudioTransfer) withObject:nil afterDelay:1];
 
    }
        
    
    if ([mode isEqualToString:@"LISTEN_SAVED"]) {
        wifiIcon.hidden = YES;
        audioPlayer = [[AudioPlayer alloc] initWithFilePath:soundFilePath];
        audioPlayer.audioPlayerDelegate = self;
        
        isPlay = NO;
        screenIcon.image = nil;
        
        micButton.hidden = YES;
        playButton.hidden = NO;
        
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
    
    //wifiNameLabel.hidden = YES;
    
    onAirLabel.textColor = [UIColor colorWithHue:0.56 saturation:0.9 brightness:0.95 alpha:1.0];
    //wifiIcon.hidden = YES;
    
    wifiIcon.image = [[UIImage imageNamed:@"wifi.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    wifiIcon.tintColor = [UIColor colorWithHue:0.56 saturation:0.9 brightness:0.95 alpha:1.0];
    
    if ([mode isEqualToString:@"SPEAK"]) {
        
#warning HERE WIFI LABEL!
        
        [self showWifiStatus];
        onAirLabel.hidden = NO;
        [self getOnAirStatus];
        checkOnAirTimer = [NSTimer scheduledTimerWithTimeInterval:3 target:self selector:@selector(getOnAirStatus)userInfo:nil repeats:YES];
        
        
        votingActive = NO;
        recievedAnswersCount = 0;
        
        screenIcon.image = [UIImage imageNamed:@"icon_mic_on.png"];
        
        micButton.hidden = NO;
        playButton.hidden = YES;
        rewindButton.hidden = YES;
        forwardButton.hidden = YES;
        
        actionTable.hidden = NO;
        progressSlider.hidden = YES;
        
        infoLabelString= [NSString stringWithFormat:@"%@: %i", listenersString, 0];
        infoLabel.text = infoLabelString;
        messagesArray = [[NSMutableArray alloc] init];
        
        if ([[sessionSetupData objectForKey:@"localRecording"] boolValue] ) {
            [self record];
        }

        
        
    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        
        //streamNameLabel.textColor = [UIColor colorWithHue:0.55 saturation:0.9 brightness:1.0 alpha:1.0];
        
        [self showWifiStatus];
        onAirLabel.hidden = NO;
        [self getOnAirStatus];
        checkOnAirTimer = [NSTimer scheduledTimerWithTimeInterval:3 target:self selector:@selector(getOnAirStatus)userInfo:nil repeats:YES];
        
        micButton.hidden = NO;
       // bigButtonBg.hidden = NO;
        
        playButton.hidden = YES;
        rewindButton.hidden = YES;
        forwardButton.hidden = YES;
        
        actionTable.hidden = YES;
        progressSlider.hidden = YES;
#warning info label interpreter
        //infoLabelString = subStreamNameString;
        //infoLabel.text = infoLabelString;
        
        infoLabelString= [NSString stringWithFormat:@"%@: %i", listenersString, 0];
        infoLabel.text = infoLabelString;
        
        streamNameLabel.text = [NSString stringWithFormat:@"%@ (%@)",  streamNameString, subStreamNameString];
        
        //[self.audioController resetAudioBuffer];
        //[self beginAudioTransfer];
        [self performSelector:@selector(beginAudioTransfer) withObject:nil afterDelay:1];

    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        wifiIcon.hidden = YES;
        screenIcon.image = [UIImage imageNamed:@"icon_mic_on.png"];
        
        [micButton setTitle:nil forState:UIControlStateNormal];
        [micButton setBackgroundImage:[UIImage imageNamed:@"button_big_rec_on.png"] forState:UIControlStateNormal];
        
        micButton.hidden = NO;
        //bigButtonBg.hidden = NO;
        
        playButton.hidden = YES;
        rewindButton.hidden = YES;
        forwardButton.hidden = YES;
        
        actionTable.hidden = YES;
        progressSlider.hidden = YES;
        
        NSDateFormatter *dateFormatter = [[NSDateFormatter alloc]init];
        NSLocale *currentLocale = [[NSLocale alloc] initWithLocaleIdentifier:LocalizationGetLanguage];
        [dateFormatter setLocale:currentLocale];
        [dateFormatter setDateStyle:NSDateFormatterLongStyle];
        NSDate *date =[NSDate date];
        NSString *formattedDateString = [dateFormatter stringFromDate:date];
        infoLabelString = [NSString stringWithFormat:@"%@",formattedDateString];;
        infoLabel.text = infoLabelString;
        
        //[micButton setImage:[UIImage imageNamed:@"button_big_on.png"] forState:UIControlStateNormal];
    }
    
    [self checkInputDevice];
    
}

- (void) viewWillAppear:(BOOL)animated
{
    ////NSLog (@"Dropbox linked from audio view: %@",[NSString stringWithFormat:@"%@",[NSNumber numberWithBool:[[DBSession sharedSession] isLinked]]]);
    [self setupLevelMeters];
    [self positionButtons];
    [actionTable reloadData];
}

- (void) viewDidAppear: (BOOL) animated {
    
    [super viewDidAppear: animated];
    [[UIApplication sharedApplication] beginReceivingRemoteControlEvents];
    [self becomeFirstResponder];
    
    //[self setupLevelMeters];
    //[self positionButtons];
    
}

-(void) positionButtons {
    float vshift = 50;
    float hshift = 70;
    
    if ([mode isEqualToString:@"SPEAK"]) {
        vshift = 100;
    }
    
    if ([mode isEqualToString:@"LISTEN_SAVED"]) {
        vshift = 75;
    }
    
    
    if (self.view.frame.size.width == 320) {
        hshift = 50;
    }
    
    micButton.center = CGPointMake(self.view.frame.size.width/2, self.view.frame.size.height/2+vshift);
    
    playButton.center = CGPointMake(self.view.frame.size.width/2, self.view.frame.size.height/2+vshift-30);
    rewindButton.center = CGPointMake(hshift, self.view.frame.size.height/2+vshift-30);
    forwardButton.center = CGPointMake(self.view.frame.size.width-hshift, self.view.frame.size.height/2+vshift-30);
}

-(void) setupLevelMeters {
    
    // Setup First Level Meter
    
    firstLevelMeterView = [[UIView alloc] initWithFrame:CGRectMake(self.view.frame.size.width-65, 40, 50, 35)];
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        firstLevelMeterView = [[UIView alloc] initWithFrame:CGRectMake(self.view.frame.size.width-65, 40, 50, 14)];
    }
    UIImageView *grayLevel = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 50, 32)];
    grayLevel.image = [UIImage imageNamed:@"LevelMeter-gray.png"];
    grayLevel.alpha = 0.25;
    
    greenLevel1 = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 50, 32)];
    greenLevel1.image = [UIImage imageNamed:@"LevelMeter-green.png"];
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        greenLevel1.image = [UIImage imageNamed:@"LevelMeter-blue.png"];
    }
    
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
        secondLevelMeterView = [[UIView alloc] initWithFrame:CGRectMake(self.view.frame.size.width-65, 58, 50, 14)];
        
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
    
}

- (BOOL) canBecomeFirstResponder {
    return YES;
}

#pragma mark -
#pragma mark METHODS








- (void)showStoreAlert:(NSString *) title
{
    NSString *alertText = SMLocalizedString(@"You can add this option through in-app purchase", nil);
    CustomAlertView *storeAlert = [[CustomAlertView alloc] initWithTitle:title
                                                                  message:alertText
                                                                 delegate:self
                                                        cancelButtonTitle:SMLocalizedString(@"Cancel",nil)
                                                        otherButtonTitles:SMLocalizedString(@"Add",nil),
                                    nil];
    //storeAlert.tag = 3;
    [storeAlert show];
}


- (void)alertView:(CustomAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex
{
  if (buttonIndex == 1) {
      ////NSLog(@"go to store");
      StoreView_iPhone *storeViewController = [[StoreView_iPhone alloc] initWithNibName:@"StoreView_iPhone" bundle:[NSBundle mainBundle]];
      storeViewController.header = SMLocalizedString(@"Store", nil);
      [self.navigationController pushViewController:storeViewController animated:YES];
  }
 
}

- (void) beginAudioTransfer
{
    [self.delegate beginAudioTransfer];
}


- (void) getOnAirStatus
{
    [self.delegate getOnAirStatus];
}

- (void) setOnAirStatus:(BOOL) status
{
    if (status) {
        [self showWifiStatus];
    }
    else {
        onAirLabel.text = SMLocalizedString(@"offline", nil);
        onAirLabel.textColor = [UIColor redColor];
        wifiIcon.hidden = YES;
    }
}

-(void) showWifiStatus {
   // NSLog(@"BOOO: %@", self.wifiNameString);
    
    
    
    if (self.wifiNameString) {
        onAirLabel.textColor = [UIColor colorWithHue:0.56 saturation:0.9 brightness:0.95 alpha:1.0];
        onAirLabel.text = self.wifiNameString;
        wifiIcon.hidden = NO;
    }
    
}


- (IBAction) muteVolume
{
    //AudioServicesPlaySystemSound(0x450);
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

-(void) checkInputDevice
{
    if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"TRANSLATE"] || [mode isEqualToString:@"VOICE_RECORDER"]) {
        if(audioController.inputDeviceIsAvailable == NO) {
            infoLabel.text = SMLocalizedString(@"Mic is not available", nil);
            infoLabel.textColor = [UIColor colorWithRed:1 green:0 blue:0 alpha:1];
            [micButton setImage:[UIImage imageNamed:@"button_big_off.png"] forState:UIControlStateNormal];
            micButton.enabled = NO;
            screenIcon.image = [UIImage imageNamed:@"icon_mic_off.png"];
            [updateTimer invalidate];
            /*
            if ([mode isEqualToString:@"VOICE_RECORDER"])
            {
                self.navigationItem.rightBarButtonItem.enabled = NO;
            }
             */
        }
        else
        {
            infoLabel.text = infoLabelString;
            infoLabel.textColor = [UIColor colorWithRed:1 green:1 blue:1 alpha:1];
            micButton.enabled = YES;
            //[micButton setImage:[UIImage imageNamed:@"button_big_mic_on.png"] forState:UIControlStateNormal];
            //screenIcon.image = [UIImage imageNamed:@"icon_mic_on.png"];
            /*
            if ([mode isEqualToString:@"VOICE_RECORDER"])
            {
                self.navigationItem.rightBarButtonItem.enabled = YES;
            }
             */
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
    
    formattedTime = [NSString stringWithFormat:@"%lu:%02lu:%02lu", (unsigned long)h, (unsigned long)m, (unsigned long)s];
    if (h<10) {
        formattedTime = [NSString stringWithFormat:@"%i%lu:%02lu:%02lu", null, (unsigned long)h, (unsigned long)m, (unsigned long)s];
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
        //[updateTimer invalidate];
        
        
        
        [micButton setBackgroundImage:[UIImage imageNamed:@"button_big_off.png"] forState:UIControlStateNormal];
        [micButton setTitleColor:[UIColor colorWithRed:.9 green:.9 blue:.9 alpha:.75] forState:UIControlStateNormal];
        screenIcon.image = [UIImage imageNamed:@"icon_mic_off.png"];
        
        if ([mode isEqualToString:@"VOICE_RECORDER"])
        {
            [updateTimer invalidate];
            [micButton setBackgroundImage:[UIImage imageNamed:@"button_big_rec_off.png"] forState:UIControlStateNormal];
            //NSLog(@"off");
        }
        
    }
    else
    {
        
        [self.audioController start];
        //updateTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(updateSessionTime)userInfo:nil repeats:YES];
        
        
        
        [micButton setBackgroundImage:[UIImage imageNamed:@"button_big_on.png"] forState:UIControlStateNormal];
        [micButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        screenIcon.image = [UIImage imageNamed:@"icon_mic_on.png"];
        
        if ([mode isEqualToString:@"VOICE_RECORDER"])
        {
            updateTimer = [NSTimer scheduledTimerWithTimeInterval:1 target:self selector:@selector(updateSessionTime)userInfo:nil repeats:YES];
            [micButton setBackgroundImage:[UIImage imageNamed:@"button_big_rec_on.png"] forState:UIControlStateNormal];
            //NSLog(@"on");
        }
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
    ////NSLog(@"babaka!");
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
        //audioPlayer = nil;
        [self unregisterForNotifications];
    }
    
    //if ([mode isEqualToString:@"SPEAK"])
    else
    {
        
        [audioController closeAudioSession];
        // Stop timer
        [timerForLevelMeter invalidate];
        [checkOnAirTimer invalidate];
        timerForLevelMeter = nil;
        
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
        //audioController = nil;
    }
    //AudioServicesPlaySystemSound(0x450);
	[self.delegate secondViewController:self didSecond:YES];
    
}

#pragma mark LISTEN_LIVE methods

- (void) record
{
    self.audioController.isRecording = YES;
    recLabel.hidden = NO;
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
        /*
        if (currTime == 0) {
            screenIcon.image = [UIImage imageNamed:@""];
            isPlay = NO;
        }
         */
    }
}


- (void) updateCurrentLevelforPlayer:(float)currLevel
{
    greenLevel1.frame = CGRectMake(0, 0, 50*((currLevel+0.1)*1.5), 32);
}

#pragma mark sharing methods
- (void) share
{
    //AudioServicesPlaySystemSound(0x450);
    
    if ([[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.listenerpack"] == YES ||
        [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.speakerpack"] == YES ||
        [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"] == YES) {
      
    sharing = [[Sharing alloc]  init];
    sharing.broadcastTitleString = streamNameString;
    sharing.soundFilePath = soundFilePath;
    
    UIActionSheet *actionSheet = [[UIActionSheet alloc] initWithTitle:SMLocalizedString(@"Export audio", nil)
                                                             delegate:self
                                                    cancelButtonTitle:SMLocalizedString(@"Cancel", nil)
                                               destructiveButtonTitle:nil
                                                    otherButtonTitles:SMLocalizedString(@"Send by mail",nil),
                                                                      SMLocalizedString(@"Upload to Dropbox",nil), nil];
	//actionSheet.actionSheetStyle = UIActionSheetStyleBlackTranslucent;
	[actionSheet showInView:self.view];
    }
    else {
        [self showStoreAlert:SMLocalizedString(@"Export audio", nil)];
    }
}

- (void)actionSheet:(UIActionSheet *)actionSheet clickedButtonAtIndex:(NSInteger)buttonIndex
{
    if (buttonIndex == 0) {
        [self checkMailClient];
    }
    else if (buttonIndex == 1) {
        [self uploadToDropbox];
    }
}

// ====================================================================================================================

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
    picker.navigationBar.barStyle = UIBarStyleBlack;
    
    if (IS_IOS7_AND_UP) {
        picker.navigationBar.tintColor = [UIColor whiteColor];
        picker.navigationBar.barStyle = UIStatusBarStyleLightContent;
    }
    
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
    
    if (IS_IOS7_AND_UP) {
        picker.navigationBar.tintColor = BLUE_COLOR;
        picker.navigationBar.barStyle = UIStatusBarStyleDefault;
    }
    /*
    picker.navigationBar.titleTextAttributes=[NSDictionary dictionaryWithObjectsAndKeys:
                                              [UIColor darkGrayColor], UITextAttributeTextColor,
                                              [UIFont fontWithName:@"HelveticaNeue-Light" size:22], UITextAttributeFont,
                                              [UIColor colorWithWhite:0 alpha:1],UITextAttributeTextShadowColor,
                                              [NSValue valueWithCGSize:CGSizeMake(0.0,0.0)], UITextAttributeTextShadowOffset, nil];
	*/
    [self presentViewController:picker animated:YES completion:nil];
}



- (void)mailComposeController:(MFMailComposeViewController*)controller didFinishWithResult:(MFMailComposeResult)result error:(NSError*)error
{
	[self dismissViewControllerAnimated:YES completion:nil];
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

// ====================================================================================================================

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
    hud.labelText = SMLocalizedString(@"Uploading...", nil);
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
    
    ////NSLog(@"File uploaded successfully to path: %@", metadata.path);
    
    hud.labelText = SMLocalizedString(@"File uploaded successfully", nil);
    hud.customView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"checkmark.png"]];
    hud.mode = MBProgressHUDModeCustomView;
    
    [self performSelector:@selector(hideHud) withObject:nil afterDelay:3];
}

- (void)restClient:(DBRestClient*)client uploadFileFailedWithError:(NSError*)error {
    ////NSLog(@"File upload failed with error - %@", error);
    hud.labelText = SMLocalizedString(@"File upload failed", nil);
    
    [self performSelector:@selector(hideHud) withObject:nil afterDelay:3];
}

- (void)restClient:(DBRestClient*)client loadedAccountInfo:(DBAccountInfo*)info
{
    ////NSLog(@"UserID: %@", [info displayName]);
    
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"dropboxConnected"];
    [[NSUserDefaults standardUserDefaults] setObject:[info displayName] forKey:@"dropboxUser"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)restClient:(DBRestClient*)client loadAccountInfoFailedWithError:(NSError*)error
{
    //NSLog(@"loadAccountInfoFailedWithError: %@", error);
}


-(void) hideHud
{
    [MBProgressHUD hideHUDForView:self.navigationController.view animated:YES];
    hud = nil;
}

// ====================================================================================================================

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
    //AudioServicesPlaySystemSound(0x450);
    [self.delegate secondViewController:self didSecond:YES];
    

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
    //AudioServicesPlaySystemSound(0x450);
    [self.delegate secondViewController:self didSecond:YES];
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
    infoLabel.text = [NSString stringWithFormat:@"%@: %li", listenersString,(long)count];
    numberOfListenersCount = (int)count;
}

#pragma mark Connection status

- (void) connectionStatus:(BOOL) status
{
    NSLog(@"connectionStatus: %@", [NSNumber numberWithBool:status]);
    
    
    if (status) {
        infoLabel.textColor = [UIColor whiteColor];
        if ([mode isEqualToString:@"LISTEN_LIVE"]) {
            infoLabel.text = SMLocalizedString(@"Connected", nil);}
            
        if ([mode isEqualToString:@"TRANSLATE"]) {
            infoLabel.text = [NSString stringWithFormat:@"%@: %li", listenersString,(long)numberOfListenersCount];}
        
        [self.hud hide:YES afterDelay:0];
        
        streamNameLabel.hidden = NO;
        timerLabel.hidden = NO;
        firstLevelMeterView.hidden = NO;
        secondLevelMeterView.hidden = NO;
        
    }
    else {
        infoLabel.text = SMLocalizedString(@"Waiting for stream", nil);
        infoLabel.textColor = [UIColor colorWithHue:0 saturation:0.7 brightness:1.0 alpha:1.0];
        
        streamNameLabel.hidden = YES;
        timerLabel.hidden = YES;
        firstLevelMeterView.hidden = YES;
        secondLevelMeterView.hidden = YES;
        
        self.hud = [MBProgressHUD showHUDAddedTo:blackBgLabel animated:YES];
        self.hud.mode = MBProgressHUDModeIndeterminate;
        self.hud.opacity = 0.0;
        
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


- (void) updatePortInfo:(NSInteger) port {
    //onAirLabel.text  = [NSString stringWithFormat:@"%li", (long)port];
    streamNameLabel.text = [NSString stringWithFormat:@"%@ - %li", self.streamNameString, (long)port];
    NSLog(@"PORT: %li", port);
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
    
     NSString *messagesCounterString = [NSString stringWithFormat:@"%li", (long)messagesCounter];
        NSString *titleString = [actionArray objectAtIndex:indexPath.row];
    
        [cell setTitle:titleString];
    
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        [cell hideCounter:YES];
    }
    
    if ([mode isEqualToString:@"SPEAK"]) {
        if (indexPath.row == 0) {
            [cell hideCounter:YES];
            if (messagesCounter >0) {
                [cell hideCounter:NO];
            }
            [cell setCounter:messagesCounterString];
        }
        if (indexPath.row == 1) {
            [cell hideCounter:YES];
            if (votingActive) {
                [cell hideCounter:NO];
            }
            NSString *counterString = [NSString stringWithFormat:@"%i/%i", recievedAnswersCount, numberOfListenersCount];
            [cell setCounter:counterString];
        }
    }

    
    cell.backgroundColor = [UIColor whiteColor];
    
    /*
    // Configure the cell...
	cell.backgroundView = [[UIImageView alloc] init];	
	cell.selectedBackgroundView = [[UIImageView alloc] init];	
	
	UIImage *rowBackground;
	UIImage *selectionBackground;
	
    rowBackground = [UIImage imageNamed:@"bg_action_cell.png"];
    selectionBackground = [UIImage imageNamed:@"bg_slider.png"];
    
	((UIImageView *)cell.backgroundView).image = rowBackground;
	((UIImageView *)cell.selectedBackgroundView).image = selectionBackground;
  */
	return cell;
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    [actionTable deselectRowAtIndexPath:[actionTable indexPathForSelectedRow] animated:YES];
    
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        if ([[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.listenerpack"] == YES ||
            [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"] == YES) {
            messageViewController.mode = mode;
            [self.navigationController pushViewController:messageViewController animated:YES];
        }
        else {
            [self showStoreAlert:SMLocalizedString(@"Messages", nil)];
        } 
    }
    
    if ([mode isEqualToString:@"SPEAK"])
    {
        if (indexPath.row == 0) {
            messageViewController.mode = mode;
            [self.navigationController pushViewController:messageViewController animated:YES];
        }
        if (indexPath.row == 1) {
            if ([[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.speakerpack"] == YES ||
                [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"] == YES) {
                voteViewController.broadcastTitleString = streamNameString;
                [self.navigationController pushViewController:voteViewController animated:YES];
            }
            else {
                [self showStoreAlert: SMLocalizedString(@"Voting", nil)];
            }
        }
    }
}

#pragma mark -
#pragma mark OTHER

- (void) didReceiveMemoryWarning {
    // Releases the view if it doesn't have a superview.
    [super didReceiveMemoryWarning];
    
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
    //printf("Kill!");
    
    [super viewDidUnload];
    //sessionSetupData = nil;
    
    [self unregisterForAudioObjectNotifications];
    audioController = nil;
    
    [self unregisterForNotifications];
    
    //[UIDevice currentDevice].proximityMonitoringEnabled= NO;

}


@end
