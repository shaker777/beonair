//
//  RootView_iPhone.m
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "RootView_iPhone.h"
#import "CustomHeader.h"
#import <QuartzCore/QuartzCore.h>

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]



#define MY_BANNER_UNIT_ID @"a15261092ec77ab"

@implementation RootView_iPhone

#ifdef CN
@synthesize adBanner = adBanner_;
#endif


#pragma mark -
#pragma mark LOAD



- (void)viewDidLoad
{
    [super viewDidLoad];

    LocalizationSetLanguage(LocalizationGetLanguage);
    
#ifdef CN
    LocalizationSetLanguage(@"zh-Hans");
#endif
    
    self.navigationItem.title = @"BeONAIR";
    
    UIBarButtonItem *settingsButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-settings.png"]
        style:UIBarButtonItemStyleBordered target:self action:@selector(settings)];
    self.navigationItem.rightBarButtonItem = settingsButtonItem;
    
    if (IS_NOT_IOS7)
    {
        self.navigationController.navigationBar.translucent = NO;
        
        UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
        self.navigationItem.backBarButtonItem = backButtonItem;
    }

    
    [self setupView];

    
    CGRect frame = [[UIScreen mainScreen] bounds];
    if (frame.size.height == 480) {
        actionTable.tableFooterView = nil;
    }
    else {
        actionTable.tableFooterView = footerView;}


#ifdef CN
    // Initialize the banner at the bottom of the screen.
    CGPoint bannerOrigin = CGPointMake(0.0,
                                 self.view.bounds.size.height -
                                 CGSizeFromGADAdSize(kGADAdSizeBanner).height-44);
    if (IS_IOS7_AND_UP) {
        bannerOrigin = CGPointMake(0.0,
                                   self.view.bounds.size.height -
                                   CGSizeFromGADAdSize(kGADAdSizeBanner).height-64);
    }
    
    // Use predefined GADAdSize constants to define the GADBannerView.
    self.adBanner = [[GADBannerView alloc] initWithAdSize:kGADAdSizeBanner origin:bannerOrigin];
    
    // Note: Edit SampleConstants.h to provide a definition for kSampleAdUnitID
    // before compiling.
    self.adBanner.adUnitID = MY_BANNER_UNIT_ID;
    self.adBanner.delegate = self;
    [self.adBanner setRootViewController:self];
    [self.view addSubview:self.adBanner];
    self.adBanner.center =
    CGPointMake(self.view.center.x, self.adBanner.center.y);
    [self.adBanner loadRequest:[self createRequest]];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(requestBanner)
                                                 name:UIApplicationWillEnterForegroundNotification
                                               object:nil];
    
    

#endif
    
    if (([[UIDevice currentDevice].systemVersion floatValue] >= 9.0)) {
        
        if (![[NSUserDefaults standardUserDefaults] boolForKey:@"showWifiAssistWarning"])
        [self showWifiAssistWarning];
    }

    
}

- (void) viewWillAppear: (BOOL) animated
{
    [self setupView];
    [super viewWillAppear: animated];
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];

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
    //request.testDevices = [NSArray arrayWithObjects:@"ef4e6e8831940afe8a014ad83304e82b", nil];
    return request;
}

#pragma mark GADBannerViewDelegate impl

// We've received an ad successfully.
- (void)adViewDidReceiveAd:(GADBannerView *)adView {
   // NSLog(@"Received ad successfully");
}

- (void)adView:(GADBannerView *)view
didFailToReceiveAdWithError:(GADRequestError *)error {
   // NSLog(@"Failed to receive ad with error: %@", [error localizedFailureReason]);
}

-(void) requestBanner
{
    //NSLog(@"Request new banner content!");
    [self.adBanner loadRequest:[self createRequest]];
}


#endif





#pragma mark -
#pragma mark METHODS

-(void) showWifiAssistWarning {
    UIAlertView* alert = [[UIAlertView alloc]
                              initWithTitle:SMLocalizedString(@"Attention", nil)
                            message:SMLocalizedString(@"Please go to \"Settings - > Mobile Data (Cellular) \", scroll to very bottom and disable \"WiFi assist\" switch. \n\"WiFi assist\" can turn your wifi off at any moment preventing BeONAIR to work properly.",nil)
                                                           delegate:self
                                                  cancelButtonTitle:@"Ok"
                                                  otherButtonTitles:SMLocalizedString(@"Settings",nil),nil];
    alert.tag = 11;
    [alert show];
}

- (void)alertView:(UIAlertView *)alertView didDismissWithButtonIndex:(NSInteger)buttonIndex
{
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"showWifiAssistWarning"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    
    if (alertView.tag == 11 && buttonIndex == 1) {
        NSURL *settingsURL = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
        [[UIApplication sharedApplication] openURL:settingsURL];
    }
}


- (void) pollTime
{
    NSDate *today = [[NSDate alloc] init];
    NSString *currentTime = [dateFormatter stringFromDate: today];
    timeLabel.text = currentTime;
}


-(void) setupView
{
    actionArray = [NSArray arrayWithObjects:SMLocalizedString(@"Listen",nil),
                   SMLocalizedString(@"Speak",nil),
                   SMLocalizedString(@"Voice recorder", nil),
                   SMLocalizedString(@"Interpreter mode",nil),
                   SMLocalizedString(@"Conference", nil),nil];
    
    actionCommentArray = [NSArray arrayWithObjects:SMLocalizedString(@"Listen to a stream",nil),
                          SMLocalizedString(@"Create a stream",nil),
                          SMLocalizedString(@"Record voice",nil),
                          SMLocalizedString(@"Connect to a stream",nil),
                          SMLocalizedString(@"Join group voice chat", nil), nil];
    
    modeArray = [NSArray arrayWithObjects:  @"LISTEN",
                                            @"SPEAK",
                                            @"VOICE_RECORDER",
                                            @"TRANSLATE",
                                            @"CONFERENCE",nil];
    
    actionIconArray = [NSArray arrayWithObjects:@"ic-listen.png",
                                                @"ic-speak.png",
                                                @"ic-mic.png",
                                                @"ic-translate.png",
                                                @"icon_conference.png",nil];
    
    [actionTable reloadData];
    
    NSDate *today = [[NSDate alloc] init];
    dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"HH:mm"];
    
    NSString *currentTime = [dateFormatter stringFromDate: today];
    timeLabel.text = currentTime;
    
    pollingTimer = [NSTimer scheduledTimerWithTimeInterval:1
                                                    target:self
                                                  selector:@selector(pollTime)
                                                  userInfo:nil
                                                   repeats:YES];
    
    NSDateFormatter *dateFormatter2 = [[NSDateFormatter alloc]init];
    NSLocale *currentLocale = [[NSLocale alloc] initWithLocaleIdentifier:LocalizationGetLanguage];
    [dateFormatter2 setLocale:currentLocale];
    [dateFormatter2 setDateStyle:NSDateFormatterFullStyle];
    NSDate *date =[NSDate date];
    NSString *formattedDateString = [dateFormatter2 stringFromDate:date];
    dateLabel.text = [NSString stringWithFormat:@"%@",formattedDateString];

    [self.view setNeedsDisplay];
}


- (void)settings
{
    SettingsView_iPhone *settingsView = [[SettingsView_iPhone alloc] initWithNibName:@"SettingsView_iPhone" bundle:nil];
    settingsView.delegate = self;
    UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:settingsView];
    if (IS_IOS7_AND_UP) {
        navigationController.navigationBar.tintColor = BLUE_COLOR;
        navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
    }
    [self presentViewController:navigationController animated:YES completion:nil];
}



#pragma mark -
#pragma mark DELEGATES

- (void)storeViewController:(StoreView_iPhone *)storeViewController didStore:(BOOL) store
{
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)settingsViewController:(SettingsView_iPhone *)settingsViewController didSettings:(BOOL) settings
{
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)firstViewController:(FirstView_iPhone *)firstViewController didFirst:(BOOL) first
{
    [self dismissViewControllerAnimated:YES completion:nil];
    [[UIApplication sharedApplication] setIdleTimerDisabled:NO];
}



#pragma mark -
#pragma mark TABLE

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    
    NSInteger count = 0;
    
#ifdef CN
    BOOL fullStatus = YES;
#else
    BOOL fullStatus = [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"];
#endif
    
#ifdef PRO
    fullStatus = YES;
#endif
    
#ifdef CORPORATE
    fullStatus = YES;
#endif

    if (fullStatus == YES) {
        count = [actionArray count]-1;
    }
    else {
        count = [actionArray count]-2;
    }
    
#ifdef CLIENT
    count =  2;
#endif 
    
    return count;

}




- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    float headerHeight= 10;
    if (IS_IOS7_AND_UP) {
        headerHeight = 20;
    }
    return headerHeight;
}


-(NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return nil;
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    return nil;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
	static NSString *MyIdentifier = @"MyIdentifier";
	CellRoot *cell = (CellRoot *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
	if(cell == nil) {
		[[NSBundle mainBundle] loadNibNamed:@"CellRoot" owner:self options:nil];
		cell = cellRoot;
	}
    
    cell.backgroundColor = [UIColor whiteColor];
    
    [cell setIcon:[actionIconArray objectAtIndex:indexPath.row]];    
    [cell setName:[actionArray objectAtIndex:indexPath.row]];
    [cell setComment:[actionCommentArray objectAtIndex:indexPath.row]];
    
#ifdef CLIENT
    if (indexPath.row == 1) {
        [cell setIcon:[actionIconArray objectAtIndex:indexPath.row+1]];
        [cell setName:[actionArray objectAtIndex:indexPath.row+1]];
        [cell setComment:[actionCommentArray objectAtIndex:indexPath.row+1]];
    }
#endif
    
    
    [cell.cellImage.layer setCornerRadius:25.0f];
    [cell.cellImage.layer setMasksToBounds:YES];
    

	return cell;
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
        
    FirstView_iPhone *firstViewController = [[FirstView_iPhone alloc] initWithNibName:@"FirstView_iPhone" bundle:[NSBundle mainBundle]];
    
    firstViewController.header = [actionArray objectAtIndex:indexPath.row];
    firstViewController.mode = [modeArray objectAtIndex:indexPath.row];
    
#ifdef CLIENT
    if (indexPath.row == 1) {
        firstViewController.header = [actionArray objectAtIndex:indexPath.row+1];
        firstViewController.mode = [modeArray objectAtIndex:indexPath.row+1];}
#endif

    if (indexPath.row == 0) {
        [self.navigationController pushViewController:firstViewController animated:YES];
    }
    
    else {
        firstViewController.delegate = self;
        UINavigationController *navigationController = [[UINavigationController alloc] initWithRootViewController:firstViewController];
        if (IS_IOS7_AND_UP) {
            navigationController.navigationBar.tintColor = BLUE_COLOR;
            navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        }
        
        
        [self presentViewController:navigationController animated:YES completion:nil];
    }
    
   [actionTable deselectRowAtIndexPath:[actionTable indexPathForSelectedRow] animated:YES];
    
    
    
}



#pragma mark -
#pragma mark OTHER

- (void)viewDidUnload
{
    [super viewDidUnload];
}






@end
