//
//  RootView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import "RootView_iPad.h"
#import "SetupView_iPad.h"

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

#define MY_BANNER_UNIT_ID @"a15261092ec77ab"

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@implementation RootView_iPad
@synthesize  appDelegate;

#ifdef CN
@synthesize adBanner = adBanner_;
#endif

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    if (IS_IOS7_AND_UP) {
        [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleDefault
                                                animated:NO];
        
        self.navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        
        self.navigationController.navigationBar.tintColor = BLUE_COLOR;
    }
     self.navigationItem.title = @"BE ON AIR";
    
    LocalizationSetLanguage(LocalizationGetLanguage);
    
#ifdef CN
    LocalizationSetLanguage(@"zh-Hans");
#endif

    [[NSNotificationCenter defaultCenter] addObserver:self
											 selector:@selector(setupView)
												 name:@"localizationChangeNotification"
											   object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
											 selector:@selector(setupView)
												 name:@"fullversionBuyedNotification"
											   object:nil];
    
    self.appDelegate = (SpeakermateAppDelegate_iPad *)[[UIApplication sharedApplication] delegate];
    
    [self setupView];
    
    footerView.frame = CGRectMake(0, self.view.bounds.size.height-50, 320, 40);
    [self.view addSubview:footerView];
    
    //actionTable.rowHeight = 60;
    actionTable.backgroundColor = [UIColor clearColor];

    selectedRow = 0;
    [actionTable selectRowAtIndexPath:[NSIndexPath indexPathForRow:selectedRow inSection:0] animated:NO scrollPosition:UITableViewScrollPositionTop];
    
   
    
    footerView.frame = CGRectMake(0, self.view.bounds.size.height-180, 320, 110);
    [self.view addSubview:footerView];
    
/*
#ifdef CN    
    // iAD
    
    if (iADStatus == YES) {
          if ([ADBannerView instancesRespondToSelector:@selector(initWithAdType:)]) {
                _bannerView = [[ADBannerView alloc] initWithAdType:ADAdTypeBanner];
            } else {
                _bannerView = [[ADBannerView alloc] init];
            }
        _bannerView.delegate = self;    
        [self.splitViewController.view addSubview:_bannerView];
    }
#endif
    */
    
#ifdef CN

    bannerOrigin = CGPointMake(0.0, self.splitViewController.view.bounds.size.height -
                                       CGSizeFromGADAdSize(kGADAdSizeBanner).height);

    self.adBanner = [[GADBannerView alloc] initWithAdSize:kGADAdSizeBanner origin:bannerOrigin];
    
    
    // Note: Edit SampleConstants.h to provide a definition for kSampleAdUnitID
    // before compiling.
    self.adBanner.adUnitID = MY_BANNER_UNIT_ID;
    self.adBanner.delegate = self;
    [self.adBanner setRootViewController:self];
    [self.splitViewController.view addSubview:self.adBanner];
    //self.adBanner.center = CGPointMake(self.view.center.x, self.adBanner.center.y);
    [self.adBanner loadRequest:[self createRequest]];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(requestBanner)
                                                 name:UIApplicationWillEnterForegroundNotification
                                               object:nil];
    
    
#endif
}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];
/*
#ifdef CN
    if (iADStatus == YES) {
        [self layoutAnimated:NO];
    }
#endif
*/
}

/*
#pragma mark -
#pragma mark iAD

#ifdef CN 
- (void) checkiADstatus
{

    if (!([[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.cn.listenerpack"] == YES ||
          [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.cn.fullversion"] == YES ||
          [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.cn.fullversion"] == YES))   {
        
        iADStatus = YES;
       // NSLog(@"iAd enabled");
    }
    else {
        iADStatus = NO;
        //NSLog(@"iAd disabled");
    }
}

- (void)willRotateToInterfaceOrientation:(UIInterfaceOrientation)toInterfaceOrientation duration:(NSTimeInterval)duration
{
    if (iADStatus == YES) {
    if (UIInterfaceOrientationIsLandscape(toInterfaceOrientation)){
        _bannerView.currentContentSizeIdentifier =
        ADBannerContentSizeIdentifierLandscape;}
    else {
        _bannerView.currentContentSizeIdentifier =
        ADBannerContentSizeIdentifierPortrait;}
    [self layoutAnimated:NO];
    }
}

- (void)layoutAnimated:(BOOL)animated
{
    
    // As of iOS 6.0, the banner will automatically resize itself based on its width.
    // To support iOS 5.0 however, we continue to set the currentContentSizeIdentifier appropriately.
    CGRect contentFrame = self.splitViewController.view.bounds;
    
    if (contentFrame.size.width < contentFrame.size.height) {
        _bannerView.currentContentSizeIdentifier = ADBannerContentSizeIdentifierPortrait;
    } else {
        _bannerView.currentContentSizeIdentifier = ADBannerContentSizeIdentifierLandscape;
    }
    
    CGRect bannerFrame = _bannerView.frame;
    if (_bannerView.bannerLoaded) {
        contentFrame.size.height -= _bannerView.frame.size.height;
        bannerFrame.origin.y = contentFrame.size.height;
    } else {
        bannerFrame.origin.y = contentFrame.size.height;
    }
    
    [UIView animateWithDuration:animated ? 0.25 : 0.0 animations:^{
        //_contentView.frame = contentFrame;
        //[_contentView layoutIfNeeded];
        _bannerView.frame = bannerFrame;
    }];
}

- (void)viewDidLayoutSubviews
{
    if (iADStatus == YES) {
    [self layoutAnimated:[UIView areAnimationsEnabled]];
    }
}

- (void)bannerViewDidLoadAd:(ADBannerView *)banner
{
    [self layoutAnimated:YES];
    //NSLog(@"iAd loaded");
}

- (void)bannerView:(ADBannerView *)banner didFailToReceiveAdWithError:(NSError *)error
{
    [self layoutAnimated:YES];
    //NSLog(@"iAd load failed: %@", error);
}

- (BOOL)bannerViewActionShouldBegin:(ADBannerView *)banner willLeaveApplication:(BOOL)willLeave
{
    return YES;
}

- (void)bannerViewActionDidFinish:(ADBannerView *)banner
{
    
}
#endif
*/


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
   // NSLog(@"Received ad successfully");
}

- (void)adView:(GADBannerView *)view
didFailToReceiveAdWithError:(GADRequestError *)error {
   // NSLog(@"Failed to receive ad with error: %@", [error localizedFailureReason]);
}

-(void)willAnimateRotationToInterfaceOrientation:(UIInterfaceOrientation)toInt
                                        duration:(NSTimeInterval)duration {
    // The updated y value for the origin.
    CGFloat yLocation;
    
    // Set a new frame to update the origin on orientation change. Remember to set
    // adSize first before you update the frame.
    if (UIInterfaceOrientationIsLandscape(toInt)) {
        //self.adBanner.adSize = kGADAdSizeSmartBannerLandscape;
        yLocation = self.splitViewController.view.frame.size.width -
        CGSizeFromGADAdSize(kGADAdSizeBanner).height;
    } else {
        //self.adBanner.adSize = kGADAdSizeSmartBannerPortrait;
        yLocation = self.splitViewController.view.frame.size.height -
        CGSizeFromGADAdSize(kGADAdSizeBanner).height;
    }
    
    CGRect frame = self.adBanner.frame;
    frame.origin = CGPointMake(0.0, yLocation);
    self.adBanner.frame = frame;
}

-(void) requestBanner
{
    //NSLog(@"Request new banner content!");
    [self.adBanner loadRequest:[self createRequest]];
}




#endif



#pragma mark -
#pragma mark METHODS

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
    
    modeArray = [NSArray arrayWithObjects:@"LISTEN",
                 @"SPEAK",
                 @"VOICE_RECORDER",
                 @"TRANSLATE",
                 @"CONFERENCE",nil];
    
    actionIconArray = [NSArray arrayWithObjects:@"ic-listen.png",
                       @"ic-speak.png",
                       @"ic-mic.png",
                       @"ic-translate.png",
                       @"icon_conference.png",nil];

    
    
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
/*
#ifdef CN 
    [self checkiADstatus];
    
    if (iADStatus == NO) {
        _bannerView.hidden = YES;
    }
#endif
 */
    [actionTable reloadData];
    [actionTable selectRowAtIndexPath:[NSIndexPath indexPathForRow:selectedRow inSection:0] animated:NO scrollPosition:UITableViewScrollPositionTop];

    [self.view setNeedsDisplay];
    
}

- (void) pollTime
{
    NSDate *today = [[NSDate alloc] init];
    NSString *currentTime = [dateFormatter stringFromDate: today];
    timeLabel.text = currentTime;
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
    return 1;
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
    
    // Configure the cell...
	cell.backgroundView = [[UIImageView alloc] init];
	UIImage *rowBackground;
    rowBackground = [UIImage imageNamed:@"cell60_plain.png"];
	((UIImageView *)cell.backgroundView).image = rowBackground;
    
	return cell;
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    //AudioServicesPlaySystemSound(0x450);
    selectedRow = (int)indexPath.row;
    //[actionTable deselectRowAtIndexPath:[actionTable indexPathForSelectedRow] animated:YES];
    
    appDelegate.setupViewController.header = [actionArray objectAtIndex:indexPath.row];
    appDelegate.setupViewController.mode = [modeArray objectAtIndex:indexPath.row];
    [appDelegate.detailNav popToRootViewControllerAnimated:YES];
    appDelegate.detailNav.navigationItem.title = [actionArray objectAtIndex:indexPath.row];
    [appDelegate.setupViewController refresh];
    
}


- (void)viewDidUnload
{
    [super viewDidUnload];
    // Release any retained subviews of the main view.
    // e.g. self.myOutlet = nil;
}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
	return YES;
}

@end
