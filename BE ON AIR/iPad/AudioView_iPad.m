//
//  AudioView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 25.04.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "AudioView_iPad.h"

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define MY_BANNER_UNIT_ID @"a15261092ec77ab"

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@implementation AudioView_iPad

@synthesize header, mode, streamNameString, subStreamNameString, delegate, messageViewController, messagesCounter, sessionSetupData, testCounter,soundFilePath, audioController, personalHotspotMode, voteViewController, votingActive, recievedAnswersCount;

#ifdef CN
@synthesize adBanner = adBanner_;
#endif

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
    
    if (IS_NOT_IOS7) {
        UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
        self.navigationItem.backBarButtonItem = backButtonItem;
    }
    onAirLabel.hidden = YES;
    recLabel.hidden = YES;
    muteLabel.hidden = YES;
    
    muteLabel.text = SMLocalizedString(@"mute", nil);
    
    //if ([mode isEqualToString:@"SPEAK"] || [mode isEqualToString:@"LISTEN_LIVE"] || [mode isEqualToString:@"TRANSLATE"])
    //{
    UIBarButtonItem *doneButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStylePlain target:self action:@selector(done)];
    self.navigationItem.rightBarButtonItem = doneButtonItem;
    //}
    
    
    onAirLabel.textColor = [UIColor colorWithHue:0.56 saturation:0.9 brightness:0.95 alpha:1.0];
    
    wifiIcon.image = [[UIImage imageNamed:@"wifi.png"] imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
    wifiIcon.tintColor = [UIColor colorWithHue:0.56 saturation:0.9 brightness:0.95 alpha:1.0];
    
    
    if ([mode isEqualToString:@"LISTEN_SAVED"])
    {
        wifiIcon.hidden = YES;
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
        wifiIcon.hidden = YES;
        UIBarButtonItem *saveButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-done.png"] style:UIBarButtonItemStyleBordered target:self action:@selector(save)];
        self.navigationItem.rightBarButtonItem = saveButtonItem;
        
        //UIBarButtonItem *cancelButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-close.png"] style:UIBarButtonItemStyleBordered target:self action:@selector(cancel)];
       
        //self.navigationItem.leftBarButtonItem = cancelButtonItem;
        
    }
    
    seconds = 0;
    progressView.hidden = YES;
    
    UIImage *minImage = [[UIImage imageNamed:@"slider_minimum_white.png"] resizableImageWithCapInsets:UIEdgeInsetsMake(0, 12, 0, 12)];
    [progressSlider setMinimumTrackImage:minImage forState:UIControlStateNormal];
    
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
    
    
    // Setup First Level Meter
    
    firstLevelMeterView = [[UIView alloc] initWithFrame:CGRectMake(255+200, 40, 50, 35)];
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        firstLevelMeterView = [[UIView alloc] initWithFrame:CGRectMake(255+200, 40, 50, 14)];
    }
    UIImageView *grayLevel = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 50, 32)];
    grayLevel.image = [UIImage imageNamed:@"LevelMeter-gray.png"];
    grayLevel.alpha = 0.25;
    
    greenLevel1 = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 50, 32)];
    greenLevel1.image = [UIImage imageNamed:@"LevelMeter-green.png"];
    if ([mode isEqualToString:@"LISTEN_LIVE"] || [mode isEqualToString:@"LISTEN_SAVED"]) {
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
        secondLevelMeterView = [[UIView alloc] initWithFrame:CGRectMake(255+200, 58, 50, 14)];
        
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
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        [actionArray addObject:SMLocalizedString(@"Messages", nil)];
    }
    if ([mode isEqualToString:@"SPEAK"]) {
        [actionArray addObject:SMLocalizedString(@"Messages", nil)];
        [actionArray addObject:SMLocalizedString(@"Voting", nil)];
    }
    
    // Position buttons
    
    micButton.frame = CGRectMake(188, 270+44, 165, 165);
    //bigButtonBg.frame = CGRectMake(188, 270+44, 165, 165);
    
    playButton.frame = CGRectMake(215, 288, 115, 115);
    rewindButton.frame = CGRectMake(120, 300, 85, 85);
    forwardButton.frame = CGRectMake(335, 300, 85, 85);
    
    
    // Init images for buttons
    
    //[micButton setImage:[UIImage imageNamed:@"button_big_mic_on.png"] forState:UIControlStateNormal];
    [playButton setImage:[UIImage imageNamed:@"button_mid_play.png"] forState:UIControlStateNormal];
    [rewindButton setImage:[UIImage imageNamed:@"button_small_rewind.png"] forState:UIControlStateNormal];
    [forwardButton setImage:[UIImage imageNamed:@"button_small_fwd.png"] forState:UIControlStateNormal];
    
    [micButton setTitle:SMLocalizedString(@"ON AIR", nil) forState:UIControlStateNormal];
    
    streamNameLabel.text = streamNameString;
    listenersString = SMLocalizedString(@"listeners", nil);
    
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
        
        //bigButtonBg.hidden = NO;
        
#ifdef CN
        
        bannerOrigin = CGPointMake(0.0, self.view.frame.size.height -
                                   CGSizeFromGADAdSize(kGADAdSizeSmartBannerPortrait).height);
        
        self.adBanner = [[GADBannerView alloc] initWithAdSize:kGADAdSizeBanner origin:bannerOrigin];
        self.adBanner.autoresizingMask = UIViewAutoresizingFlexibleBottomMargin;
        
        // Note: Edit SampleConstants.h to provide a definition for kSampleAdUnitID
        // before compiling.
        self.adBanner.adUnitID = MY_BANNER_UNIT_ID;
        self.adBanner.delegate = self;
        [self.adBanner setRootViewController:self];
        [self.view addSubview:self.adBanner];
        self.adBanner.center = CGPointMake(self.view.center.x, self.adBanner.center.y);
        [self.adBanner loadRequest:[self createRequest]];
        
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(requestBanner)
                                                     name:UIApplicationWillEnterForegroundNotification
                                                   object:nil];
        
        
#endif
    }
        
    
    
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        
        [self showWifiStatus];
        onAirLabel.hidden = NO;
        [self getOnAirStatus];
        checkOnAirTimer = [NSTimer scheduledTimerWithTimeInterval:3 target:self selector:@selector(getOnAirStatus)userInfo:nil repeats:YES];
        
        actionTable.frame = CGRectMake(0, 155, 540, 40);
        
        micButton.hidden = YES;
        //bigButtonBg.hidden = YES;
        playButton.hidden = YES;
        rewindButton.hidden = YES;
        forwardButton.hidden = YES;
        
        screenIcon.hidden = YES;
        
        infoLabelString = SMLocalizedString(@"Connected", nil);
        infoLabel.text = infoLabelString;
        
        actionTable.hidden = NO;
        
        screenIcon.image = [UIImage imageNamed:@"icon_online.png"];;
        if ([[sessionSetupData objectForKey:@"allowRecording"] boolValue]) {
            screenIcon.image = nil;
        }
        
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
        onAirLabel.hidden = YES;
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
        
        //bigButtonBg.hidden = YES;
        
    }
    
    
    if ([mode isEqualToString:@"SPEAK"]) {
        
        [self showWifiStatus];
        onAirLabel.hidden = NO;
        [self getOnAirStatus];
        checkOnAirTimer = [NSTimer scheduledTimerWithTimeInterval:3 target:self selector:@selector(getOnAirStatus)userInfo:nil repeats:YES];
        
        actionTable.frame = CGRectMake(0, 155, 540, 80);
        
        if (self.wifiNameString) {
            onAirLabel.textColor = [UIColor colorWithHue:0.56 saturation:0.9 brightness:0.95 alpha:1.0];
            onAirLabel.text = [NSString stringWithFormat:@"%@: %@",@"Wifi", self.wifiNameString];
        }
        
        // Mute volume
        [audioController muteVolume];
        [muteButton setImage:[UIImage imageNamed:@"volume_off.png"] forState:UIControlStateNormal];
        muteLabel.hidden = NO;
        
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
        
        onAirLabel.hidden = NO;
        [self getOnAirStatus];
        checkOnAirTimer = [NSTimer scheduledTimerWithTimeInterval:3 target:self selector:@selector(getOnAirStatus)userInfo:nil repeats:YES];
    }
    
    if ([mode isEqualToString:@"TRANSLATE"]) {
        
        [self showWifiStatus];
        onAirLabel.hidden = NO;
        [self getOnAirStatus];
        checkOnAirTimer = [NSTimer scheduledTimerWithTimeInterval:3 target:self selector:@selector(getOnAirStatus)userInfo:nil repeats:YES];
        
        micButton.hidden = NO;
        playButton.hidden = YES;
        rewindButton.hidden = YES;
        forwardButton.hidden = YES;
        
        actionTable.hidden = YES;
        progressSlider.hidden = YES;
        
        //infoLabelString = subStreamNameString;
        //infoLabel.text = infoLabelString;
        
        infoLabelString= [NSString stringWithFormat:@"%@: %i", listenersString, 0];
        infoLabel.text = infoLabelString;
        
        streamNameLabel.text = [NSString stringWithFormat:@"%@ (%@)",  streamNameString, subStreamNameString];
        
        micButton.frame = CGRectMake(188, 270, 165, 165);
        //bigButtonBg.frame = CGRectMake(188, 270, 165, 165);
        
        [self performSelector:@selector(beginAudioTransfer) withObject:nil afterDelay:1];
    }
    
    if ([mode isEqualToString:@"VOICE_RECORDER"])
    {
        onAirLabel.hidden = YES;
        wifiIcon.hidden = YES;
        // Mute volume
        [audioController muteVolume];
        [muteButton setImage:[UIImage imageNamed:@"volume_off.png"] forState:UIControlStateNormal];
        muteLabel.hidden = NO;
        
        screenIcon.image = [UIImage imageNamed:@"icon_mic_on.png"];
        micButton.frame = CGRectMake(188, 270, 165, 165);
        //bigButtonBg.frame = CGRectMake(188, 270, 165, 165);
        
        micButton.hidden = NO;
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
        
        [micButton setTitle:nil forState:UIControlStateNormal];
        [micButton setBackgroundImage:[UIImage imageNamed:@"button_big_rec_on.png"] forState:UIControlStateNormal];

        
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

#ifdef CN
#pragma mark GADRequest generation

// Here we're creating a simple GADRequest and whitelisting the application
// for test ads. You should request test ads during development to avoid
// generating invalid impressions and clicks.
- (GADRequest *)createRequest {
    GADRequest *request = [GADRequest request];
    // Make the request for a test ad. Put in an identifier for the simulator as
    // well as any devices you want to receive test ads.
    //request.testDevices = [NSArray arrayWithObjects:GAD_SIMULATOR_ID, nil];
    return request;
}

#pragma mark GADBannerViewDelegate impl

// We've received an ad successfully.
- (void)adViewDidReceiveAd:(GADBannerView *)adView {
    //NSLog(@"Received ad successfully");
}

- (void)adView:(GADBannerView *)view
didFailToReceiveAdWithError:(GADRequestError *)error {
   // NSLog(@"Failed to receive ad with error: %@", [error localizedFailureReason]);
}

-(void) requestBanner
{
   // NSLog(@"Request new banner content!");
    [self.adBanner loadRequest:[self createRequest]];
}

#endif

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
    }
    
}

-(void) showWifiStatus {
    //NSLog(@"BOOO: %@", self.wifiNameString);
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
            infoLabel.text = SMLocalizedString(@"Mic is not available", nil);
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
    //AudioServicesPlaySystemSound(0x450);
	[self.delegate audioViewController:self didAudio:YES];
    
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
    }
}


- (void) updateCurrentLevelforPlayer:(float)currLevel
{
    greenLevel1.frame = CGRectMake(0, 0, 50*((currLevel+0.1)*1.5), 32);
}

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
        CGRect buttonFrame = CGRectMake(25, -10, 1, 1);
        [actionSheet showFromRect: buttonFrame inView: self.view animated: YES];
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
    hud.labelText = SMLocalizedString(@"File upload failed",nil);
    
    [self performSelector:@selector(hideHud) withObject:nil afterDelay:3];
}

-(void) hideHud
{
    [MBProgressHUD hideHUDForView:self.navigationController.view animated:YES];
    hud = nil;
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
    //AudioServicesPlaySystemSound(0x450);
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
    infoLabel.text = [NSString stringWithFormat:@"%@: %i", listenersString, (int)count];
    numberOfListenersCount = (int)count;
}


- (void) connectionStatus:(BOOL) status
{
    NSLog(@"connectionStatus: %@", [NSNumber numberWithBool:status]);
    
    
    if (status) {
        infoLabel.textColor = [UIColor whiteColor];
        if ([mode isEqualToString:@"LISTEN_LIVE"]) {
            infoLabel.text = SMLocalizedString(@"Connected", nil);}
        
        if ([mode isEqualToString:@"TRANSLATE"]) {
            infoLabel.text = [NSString stringWithFormat:@"%@: %li", listenersString,(long)numberOfListenersCount];}
        
        [hud hide:YES afterDelay:0];
        
        streamNameLabel.hidden = NO;
        timerLabel.hidden = NO;
        firstLevelMeterView.hidden = NO;
        secondLevelMeterView.hidden = NO;
        
    }
    else {
        infoLabel.text = SMLocalizedString(@"Waiting for stream...", nil);
        infoLabel.textColor = [UIColor redColor];
        
        streamNameLabel.hidden = YES;
        timerLabel.hidden = YES;
        firstLevelMeterView.hidden = YES;
        secondLevelMeterView.hidden = YES;
        
        hud = [MBProgressHUD showHUDAddedTo:blackBgLabel animated:YES];
        hud.mode = MBProgressHUDModeIndeterminate;
        hud.opacity = 0.0;
        
    }
    
    /*
    if (status) {
        infoLabel.text = SMLocalizedString(@"Connected", nil);
        infoLabel.textColor = [UIColor whiteColor];
        if ([mode isEqualToString:@"TRANSLATE"]) {
            infoLabel.text = subStreamNameString;
            infoLabel.textColor = [UIColor whiteColor];
        }
    }
    else {
        infoLabel.text = SMLocalizedString(@"Disconnected", nil);
        infoLabel.textColor = [UIColor redColor];
    }
    */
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
    
    NSString *messagesCounterString = [NSString stringWithFormat:@"%li", (long)messagesCounter];
    NSString *messagesString = [actionArray objectAtIndex:indexPath.row];
    
    [cell setTitle:messagesString];
    
    if ([mode isEqualToString:@"LISTEN_LIVE"]) {
        [cell hideCounter:YES];
    }
    
    if ([mode isEqualToString:@"SPEAK"]) {
        if (indexPath.row == 0 ) {
            [cell hideCounter:YES];
            if (messagesCounter >0) {
                [cell hideCounter:NO];
            }
            [cell setCounter:messagesCounterString];
        }
        if (indexPath.row == 1 ) {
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
            [self setupMessagesPOPView];
        }
        else {
            [self showStoreAlert:SMLocalizedString(@"Messages", nil)];
        }
    }
    
    if ([mode isEqualToString:@"SPEAK"])
    {
        if (indexPath.row == 0) {
            messageViewController.mode = mode;
            [self setupMessagesPOPView];
        }
        if (indexPath.row == 1) {
            if ([[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.speakerpack"] == YES ||
                [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"] == YES) {
                voteViewController.broadcastTitleString = streamNameString;
                [self setupVotePOPView];
            }
            else {
                [self showStoreAlert: SMLocalizedString(@"Voting", nil)];
            }
        }
    }
}

-(void) setupMessagesPOPView
{
    messageViewController.mode = mode;
    UINavigationController *navbar = [[UINavigationController alloc]  initWithRootViewController:messageViewController];
    
    if (IS_IOS7_AND_UP) {
        navbar.navigationBar.tintColor = BLUE_COLOR;
        navbar.navigationBar.barStyle = UIStatusBarStyleDefault;
    }
    /*
    navbar.navigationBar.titleTextAttributes=[NSDictionary dictionaryWithObjectsAndKeys:
                                                      [UIColor darkGrayColor], UITextAttributeTextColor,
                                                      [UIFont fontWithName:@"HelveticaNeue-Light" size:22], UITextAttributeFont,
                                                      [UIColor colorWithWhite:0 alpha:1],UITextAttributeTextShadowColor,
                                                      [NSValue valueWithCGSize:CGSizeMake(0.0,0.0)], UITextAttributeTextShadowOffset, nil];
    */
    /*
    if (IS_IOS7_AND_UP) {
        navbar.navigationBar.tintColor = [UIColor whiteColor];
        navbar.navigationBar.barStyle = UIStatusBarStyleLightContent;
    }
     */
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
    if (IS_IOS7_AND_UP) {
        voteNavbar.navigationBar.tintColor = BLUE_COLOR;
        voteNavbar.navigationBar.barStyle = UIStatusBarStyleDefault;
    }
    /*
    voteNavbar.navigationBar.titleTextAttributes=[NSDictionary dictionaryWithObjectsAndKeys:
                                                      [UIColor darkGrayColor], UITextAttributeTextColor,
                                                      [UIFont fontWithName:@"HelveticaNeue-Light" size:22], UITextAttributeFont,
                                                      [UIColor colorWithWhite:0 alpha:1],UITextAttributeTextShadowColor,
                                                      [NSValue valueWithCGSize:CGSizeMake(0.0,0.0)], UITextAttributeTextShadowOffset, nil];
    */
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
