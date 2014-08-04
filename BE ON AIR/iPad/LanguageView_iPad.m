//
//  LanguageView_iPad.m
//  Speakermate
//
//  Created by Alexander Troitsky on 25.07.13.
//  Copyright (c) 2013 shaker@me.com. All rights reserved.
//

#import "LanguageView_iPad.h"

#define IS_IOS7_AND_UP ([[UIDevice currentDevice].systemVersion floatValue] >= 7.0)
#define IS_NOT_IOS7 ([[UIDevice currentDevice].systemVersion floatValue] < 7.0)

@implementation LanguageView_iPad

- (void)viewDidLoad
{
    [super viewDidLoad];
    self.navigationItem.title = SMLocalizedString(@"Language", nil);
    languagesArray = [[NSBundle mainBundle] localizations];
    
#ifdef CN
    languagesArray = [[NSArray alloc] initWithObjects:@"zh-Hans", @"zh-Hant", nil];
#endif
    
    if (IS_NOT_IOS7) {
    UIBarButtonItem *backButtonItem = [[UIBarButtonItem alloc]initWithImage:[UIImage imageNamed:@"bar-button-arrow.png"] style:UIBarButtonItemStyleBordered target:self action:nil];
    self.navigationItem.backBarButtonItem = backButtonItem;
    }

}

-(void) viewWillAppear:(BOOL)animated {
    [self.navigationController.navigationBar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
    self.contentSizeForViewInPopover = CGSizeMake(320, 460);
}

-(void) refreshView
{
    self.navigationItem.title = SMLocalizedString(@"Language", nil);
    [self.view setNeedsDisplay];
}

#pragma mark -
#pragma mark TABLE

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    float headerHeight= 10;
    if (IS_IOS7_AND_UP) {
        headerHeight = 1;
    }
    return headerHeight;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [languagesArray count];
}


// Customize the appearance of table view cells.
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *MyIdentifier = @"MyIdentifier";
    
    CellLanguage *cell = (CellLanguage *)[tableView dequeueReusableCellWithIdentifier:MyIdentifier];
    if(cell == nil) {
        [[NSBundle mainBundle] loadNibNamed:@"CellLanguage" owner:self options:nil];
        cell = cellLanguage;
    }
    
    cell.backgroundColor = [UIColor whiteColor];
    
    NSString *langID = [languagesArray objectAtIndex:indexPath.row];
    NSLocale *currentLocale = [[NSLocale alloc] initWithLocaleIdentifier:langID];
    
    NSString *lang = [currentLocale displayNameForKey:NSLocaleIdentifier value:langID];
    [cell setTitle:lang];
    
    CGRect frame = CGRectMake(0.0, 0.0, 30, 30);
    UIImageView* checkmarkView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"checkmark.png"]];
    checkmarkView.frame = frame;
    
    NSString *currentLanguage = LocalizationGetLanguage;
    if ([currentLanguage isEqualToString:langID]) {
        cell.accessoryView = checkmarkView;
    }
    else {
        cell.accessoryView = nil;
    }
    
	return cell;
    
    
}


#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    AudioServicesPlaySystemSound(0x450);
    [languagesTable deselectRowAtIndexPath:[languagesTable indexPathForSelectedRow] animated:YES];
    
    NSString *langID = [languagesArray objectAtIndex:indexPath.row];
    LocalizationSetLanguage(langID);
    
    [self refreshView];
    [languagesTable reloadData];
    [self.navigationController popToRootViewControllerAnimated:YES];
    
}


- (void)didReceiveMemoryWarning
{
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

@end
