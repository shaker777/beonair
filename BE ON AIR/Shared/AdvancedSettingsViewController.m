//
//  AdvancedSettingsViewController.m
//  BE ON AIR
//
//  Created by Alexander Troitsky on 07.04.16.
//  Copyright © 2016 shaker@me.com. All rights reserved.
//

#import "AdvancedSettingsViewController.h"
#import "LocalizationSystem.h"

#define BLUE_COLOR [UIColor colorWithRed:0 green:.55 blue:1 alpha:1]
#define IPAD UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad


@interface AdvancedSettingsViewController () <UITextFieldDelegate>

@end

@implementation AdvancedSettingsViewController


- (void)viewDidLoad {
    [super viewDidLoad];
    self.tableView.backgroundColor = [UIColor colorWithWhite:0.98 alpha:1.0];
    self.title = SMLocalizedString(@"Advanced settings", nil);
    
    self.tableView.tintColor = [UIColor colorWithHue:.6 saturation:.9 brightness:.7 alpha:1.0];
    self.tableView.rowHeight = 50;
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeInteractive;
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self setupResetButton];
}

-(void) setupResetButton {
    UIView *footerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.tableView.frame.size.width, 80)];
    if (IPAD) {
        footerView.frame = CGRectMake(0, 0, 320, 80);
    }
    footerView.backgroundColor = [UIColor clearColor];
    
    UIButton *resetButton = [UIButton buttonWithType:UIButtonTypeSystem];
    resetButton.frame = CGRectMake(0, 0, 280, 50);
    resetButton.center = CGPointMake(footerView.center.x, footerView.center.y-15);
    [resetButton setTitle:SMLocalizedString(@"Reset", nil) forState:UIControlStateNormal];
    resetButton.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    [resetButton setTintColor:[UIColor whiteColor]];
    resetButton.backgroundColor = BLUE_COLOR;
    resetButton.layer.cornerRadius = 16;
    [resetButton addTarget:self action:@selector(resetAction) forControlEvents:UIControlEventTouchUpInside];
    [footerView addSubview:resetButton];
    
    
    
    self.tableView.tableFooterView = footerView;
    
    
}

-(void) resetAction {
    NSLog(@"Reset action");
    
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"udp_ttl"];
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"buffer_size"];
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"sampleRate"];
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"control_port"];
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"audio_port"];
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"mult"];
    [[NSUserDefaults standardUserDefaults] setObject:@"224.0.0.251" forKey:@"broadcastHost"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self.tableView reloadData];
}

- (void) updateValue:(UIStepper *) sender {
    
    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:0 inSection:sender.tag];
    UITableViewCell *cell = [self.tableView cellForRowAtIndexPath:indexPath];
    if (sender.tag == 0) {
        cell.textLabel.text = [NSString stringWithFormat:@"%@:  %i", @"UDP TTL", (int)sender.value];
        NSNumber *myNumber = [NSNumber numberWithDouble:sender.value];
        if (myNumber) {
            [[NSUserDefaults standardUserDefaults] setObject:myNumber forKey:@"udp_ttl"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }
    else {
        cell.textLabel.text = [NSString stringWithFormat:@"%@:  %i", @"Audio buffer size", (int)sender.value];
        NSNumber *myNumber = [NSNumber numberWithDouble:sender.value];
        if (myNumber) {
            [[NSUserDefaults standardUserDefaults] setObject:myNumber forKey:@"buffer_size"];
            [[NSUserDefaults standardUserDefaults] synchronize];
        }
    }

}

#pragma mark - TableView DataSource Implementation

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 5;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 3) {
        return 2;
    }
    return 1;
}

-(NSString *) tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) {
        return @"\nWhen working in WiFi infrastructure consisting of more than one router, like router->repeater or main switch with lot of access points it's recommended to try different setting from 1 to 2 or 3 to determine which settings allow maximum packets reach listener's device.";
    
    }
    
    else if (section == 1) {
        return @"Increase buffer size in case of weak wifi network to avoid audio glitches. Warning - increasing buffer will increase audio latency. For Listening only.";}
    
    else if (section == 2) {
        return @"Audio quality";
    }
    
    else if (section == 3) {
        return @"Override automatic setting for multicast and control ports. Port numbers should be different from ports on another devices with interpreter or speaker running.";}
    
    //else if (section == 4) {
    //    return @"Number of packets";}
    
    return @"Broadcast address. Default 224.0.0.251";
}
        
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"Cell";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellIdentifier];
    
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.textLabel.font = [UIFont fontWithName:@"Roboto-Medium" size:18];

    
    if (indexPath.section == 0) {
        UIStepper *stepper = [[UIStepper alloc]initWithFrame:CGRectMake(0, 0, 94, 30)];
        stepper.tag = 0;
        stepper.minimumValue = 1;
        stepper.stepValue = 1;
        stepper.value = 1;
        if ([[NSUserDefaults standardUserDefaults] objectForKey:@"udp_ttl"]) {
            NSNumber *ttlNum = [[NSUserDefaults standardUserDefaults] objectForKey:@"udp_ttl"];
            stepper.value = [ttlNum doubleValue];}
        [stepper addTarget:self action:@selector(updateValue:) forControlEvents:UIControlEventValueChanged];
        
        cell.accessoryView = stepper;
        
        cell.textLabel.text = [NSString stringWithFormat:@"%@:  %i", @"UDP TTL", (int)stepper.value];
        return cell;
    }
    else if (indexPath.section == 1) {
        UIStepper *stepper = [[UIStepper alloc]initWithFrame:CGRectMake(0, 0, 94, 30)];
        stepper.tag = 1;
        stepper.minimumValue = 4;
        stepper.stepValue = 1;
        stepper.value = 4;
        if ([[NSUserDefaults standardUserDefaults] objectForKey:@"buffer_size"]) {
            NSNumber *ttlNum = [[NSUserDefaults standardUserDefaults] objectForKey:@"buffer_size"];
            stepper.value = [ttlNum doubleValue];}
        [stepper addTarget:self action:@selector(updateValue:) forControlEvents:UIControlEventValueChanged];
        cell.accessoryView = stepper;
        
        cell.textLabel.text = [NSString stringWithFormat:@"%@:  %i", @"Audio buffer size", (int)stepper.value];
        return cell;
    }
    
    else if (indexPath.section == 3) {
        if (indexPath.row == 0) {
            UITextField *txtField = [[UITextField alloc] initWithFrame:CGRectMake(0, 0, 150, 30)];
            txtField.tag = 1;
            txtField.placeholder = @"automatic";
            txtField.clearButtonMode = UITextFieldViewModeWhileEditing;
            txtField.textAlignment = NSTextAlignmentRight;
            txtField.keyboardType = UIKeyboardTypeNumberPad;
            txtField.borderStyle = UITextBorderStyleRoundedRect;
            txtField.delegate = self;
            if ([[NSUserDefaults standardUserDefaults] objectForKey:@"control_port"]) {
                NSNumber *controlPortNum = [[NSUserDefaults standardUserDefaults] objectForKey:@"control_port"];
                txtField.text = [NSString stringWithFormat:@"%@", controlPortNum];}
            cell.accessoryView  = txtField;
            cell.textLabel.text = @"Control port";
            return cell;
        }
        
        else {
            
            UITextField *txtField = [[UITextField alloc] initWithFrame:CGRectMake(0, 0, 150, 30)];
            txtField.tag = 2;
            txtField.textAlignment = NSTextAlignmentRight;
            txtField.placeholder = @"automatic";
            txtField.clearButtonMode = UITextFieldViewModeWhileEditing;
            txtField.borderStyle = UITextBorderStyleRoundedRect;
            txtField.keyboardType = UIKeyboardTypeNumberPad;
            txtField.delegate = self;
            cell.textLabel.text = @"Audio port";
            if ([[NSUserDefaults standardUserDefaults] objectForKey:@"audio_port"]) {
                NSNumber *audioPortNum = [[NSUserDefaults standardUserDefaults] objectForKey:@"audio_port"];
                txtField.text = [NSString stringWithFormat:@"%@", audioPortNum];}
            cell.accessoryView  = txtField;

            return cell;
        }
    }
    
    else if (indexPath.section == 4) {
        
        UITextField *txtField = [[UITextField alloc] initWithFrame:CGRectMake(0, 0, 300, 30)];
        txtField.tag = 3;
        txtField.textAlignment = NSTextAlignmentCenter;
        txtField.clearButtonMode = UITextFieldViewModeWhileEditing;
        txtField.borderStyle = UITextBorderStyleRoundedRect;
        //txtField.keyboardType = UIKeyboardTypeNumberPad;
        txtField.delegate = self;
        cell.textLabel.text = nil;
        if ([[NSUserDefaults standardUserDefaults] objectForKey:@"broadcastHost"]) {
            NSString *broadcastHost = [[NSUserDefaults standardUserDefaults] objectForKey:@"broadcastHost"];
            txtField.text = broadcastHost;}
        cell.accessoryView  = txtField;
        
        
        return cell;
    }

    
    UISwitch *mySwitch = [[UISwitch alloc] init];
    mySwitch.on = YES;
    
    [mySwitch addTarget:self action:@selector(setSampleRateValue:) forControlEvents:UIControlEventValueChanged];
    
    cell.textLabel.text = @"High";
    NSNumber *sampleRate = [[NSUserDefaults standardUserDefaults] valueForKey:@"sampleRate"];
    if (sampleRate) {
        float value = [sampleRate floatValue];
        cell.textLabel.text = @"High";
        if (value == 8000) {
            mySwitch.on = NO;
            cell.textLabel.text = @"Low";
        }
    }
    
    cell.accessoryView = mySwitch;
    
    return cell;
}

-(void) setSampleRateValue:(UISwitch *) sender {
    float val = 8000;
    
    if (sender.isOn) {
        val = 16000;
    }
    
    NSNumber *sampleRateNum = [NSNumber numberWithFloat:val];
    [[NSUserDefaults standardUserDefaults] setObject:sampleRateNum forKey:@"sampleRate"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    //NSLog(@"Set Sample rate: %@", [[NSUserDefaults standardUserDefaults] objectForKey:@"sampleRate"]);
    
    [self.tableView reloadData];
}

#pragma mark - Text Input

- (BOOL)textFieldShouldBeginEditing:(UITextField *)textField {
    return YES;
}

-(void) textFieldDidBeginEditing:(UITextField *)textField {
    
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    
    NSNumber *num = [NSNumber numberWithInteger:textField.text.integerValue];
    if (textField.tag == 1) {
        NSLog(@"control port: %@", textField.text);
        [[NSUserDefaults standardUserDefaults] setObject:num forKey:@"control_port"];
        if (textField.text.length == 0) {
            [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"control_port"];
        }
    }
    else if (textField.tag == 2) {
        NSLog(@"audio port: %@", textField.text);
        [[NSUserDefaults standardUserDefaults] setObject:num forKey:@"audio_port"];
        if (textField.text.length == 0) {
            [[NSUserDefaults standardUserDefaults] removeObjectForKey:@"audio_port"];
        }
    }
    
    else if (textField.tag == 3) {
        NSLog(@"broadcast host: %@", textField.text);
        [[NSUserDefaults standardUserDefaults] setObject:textField.text forKey:@"broadcastHost"];
        
    }
    
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self.tableView reloadData];
}


- (BOOL)textFieldShouldReturn:(UITextField *)currentTextField {
    [currentTextField resignFirstResponder];
    return YES;
}


- (void)MySegmentControlAction:(UISegmentedControl *)segment
{
    NSNumber *numPackets = @(segment.selectedSegmentIndex+1);
    [[NSUserDefaults standardUserDefaults] setObject:numPackets forKey:@"mult"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [self.tableView reloadData];
    
}

//if ([[NSUserDefaults standardUserDefaults] objectForKey:@"mult"]) {
 //   mult = [[NSUserDefaults standardUserDefaults] objectForKey:@"mult"];
//}


@end
