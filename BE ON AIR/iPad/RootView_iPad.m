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



- (void)viewDidLoad
{
    [super viewDidLoad];
    
    if (IS_IOS7_AND_UP) {
        [[UIApplication sharedApplication] setStatusBarStyle:UIStatusBarStyleDefault
                                                animated:NO];
        
        self.navigationController.navigationBar.barStyle = UIStatusBarStyleDefault;
        
        self.navigationController.navigationBar.tintColor = BLUE_COLOR;
    }
     self.navigationItem.title = @"BeONAIR";
    
#ifdef TESTER
    self.navigationItem.title = @"SpeakEasy";
#endif
    
    LocalizationSetLanguage(LocalizationGetLanguage);
    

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
    
    actionTable.backgroundColor = [UIColor clearColor];

    selectedRow = 0;
    [actionTable selectRowAtIndexPath:[NSIndexPath indexPathForRow:selectedRow inSection:0] animated:NO scrollPosition:UITableViewScrollPositionTop];
    
   
    
    footerView.frame = CGRectMake(0, self.view.bounds.size.height-180, 320, 110);
    [self.view addSubview:footerView];
    

    

}

- (void)viewDidAppear:(BOOL)animated
{
    [super viewDidAppear:animated];

}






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
    
#ifdef TESTER
    BOOL fullStatus = YES;
#else
    BOOL fullStatus = [[NSUserDefaults standardUserDefaults] boolForKey:@"com.speakermate.beonair.fullversion"];
#endif
    
#ifdef PRO
    fullStatus = YES;
#endif
    
#ifdef CORPORATE
    fullStatus = YES;
    //return 3;
#endif
    
    if (fullStatus == YES) {
        count = [actionArray count]-1;
    }
    else {
        count = [actionArray count]-2;
    }
    
#ifdef LISTENER
    count =  2;
#endif
    
#ifdef TESTER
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
    
#ifdef LISTENER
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
    
    selectedRow = (int)indexPath.row;
    
    appDelegate.setupViewController.header = [actionArray objectAtIndex:indexPath.row];
    appDelegate.setupViewController.mode = [modeArray objectAtIndex:indexPath.row];
    appDelegate.detailNav.navigationItem.title = [actionArray objectAtIndex:indexPath.row];
    
#ifdef LISTENER
    if (indexPath.row==1) {
        appDelegate.setupViewController.header = [actionArray objectAtIndex:indexPath.row+1];
        appDelegate.setupViewController.mode = [modeArray objectAtIndex:indexPath.row+1];
        appDelegate.detailNav.navigationItem.title = [actionArray objectAtIndex:indexPath.row+1];
    }
#endif
    
    
    [appDelegate.detailNav popToRootViewControllerAnimated:YES];
    [appDelegate.setupViewController refresh];
    
}


- (void)viewDidUnload
{
    [super viewDidUnload];

}

- (BOOL)shouldAutorotateToInterfaceOrientation:(UIInterfaceOrientation)interfaceOrientation
{
	return YES;
}

@end
