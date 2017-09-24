//
//  LanguagesViewController.m
//  BeONAIR
//
//  Created by Alexander Troitsky on 24.09.17.
//  Copyright © 2017 shaker@me.com. All rights reserved.
//

#import "LanguagesViewController.h"
#import "LocalizationSystem.h"

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]


@interface LanguagesViewController ()
@property (nonatomic, strong) NSArray *languagesArray;
@end

@implementation LanguagesViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    
    self.navigationItem.title = SMLocalizedString(@"Language", nil);
    self.languagesArray = [[NSBundle mainBundle] localizations];
    self.tableView.tintColor = BLUE_COLOR;
}

-(void) refreshView
{
    self.navigationItem.title = SMLocalizedString(@"Language", nil);
    [self.view setNeedsDisplay];
}



#pragma mark - Table view data source

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.languagesArray.count;
}


- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"Cell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    
    cell.textLabel.textColor = [UIColor darkTextColor];
    cell.textLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:17];

    cell.selectionStyle = UITableViewCellSelectionStyleGray;
    cell.accessoryType = UITableViewCellAccessoryNone;
    
    NSString *langID = [self.languagesArray objectAtIndex:indexPath.row];
    NSLocale *currentLocale = [[NSLocale alloc] initWithLocaleIdentifier:langID];
    NSString *lang = [currentLocale displayNameForKey:NSLocaleIdentifier value:langID];
    
    cell.textLabel.text = lang;
    
    cell.accessoryType = UITableViewCellAccessoryNone;
    
    NSString *currentLanguage = LocalizationGetLanguage;
    if ([currentLanguage isEqualToString:langID]) {
        cell.accessoryType = UITableViewCellAccessoryCheckmark;
    }
    
    return cell;
}

#pragma mark Table view delegate

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
    [self.tableView deselectRowAtIndexPath:[self.tableView indexPathForSelectedRow] animated:YES];
    
    NSString *langID = [self.languagesArray objectAtIndex:indexPath.row];
    LocalizationSetLanguage(langID);
    
    [self refreshView];
    [self.tableView reloadData];
    [self.navigationController popToRootViewControllerAnimated:YES];
    
}


@end
