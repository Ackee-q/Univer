import xml.etree.ElementTree as ET
import re

tree = ET.parse('/tmp/laba2_updated.xml')
root = tree.getroot()

# subnet mapping: regex to match device name -> (subnet_prefix, current_host_id)
# the current_host_id will increment for each device found in that subnet
subnets = [
    (re.compile(r'PC\d+ Room A'), '192.168.10', 2),
    (re.compile(r'PC\d+ Room B'), '192.168.20', 2),
    (re.compile(r'PC\d+ PS Room'), '192.168.30', 2),
    (re.compile(r'Server0'), '192.168.40', 2),
    (re.compile(r'Laptop\d+ Reception|Printer0'), '192.168.90', 2),
    (re.compile(r'PC\d+ VIP A'), '192.168.60', 2),
    (re.compile(r'PC\d+ VIP B'), '192.168.70', 2)
]

devices = root.find('NETWORK/DEVICES')
if devices is not None:
    for dev in devices:
        eng = dev.find('ENGINE')
        if eng is None:
            continue
        
        name = eng.findtext('NAME', '')
        
        # Find which subnet this device belongs to
        matched_subnet = None
        for (pattern, prefix, host_id) in subnets:
            if pattern.search(name):
                matched_subnet = (prefix, host_id)
                # increment the host ID in the array for the next device
                idx = subnets.index((pattern, prefix, host_id))
                subnets[idx] = (pattern, prefix, host_id + 1)
                break
                
        if matched_subnet:
            prefix, host_id = matched_subnet
            ip = f'{prefix}.{host_id}'
            gw = f'{prefix}.1'
            subnet_mask = '255.255.255.0'
            
            # 1. Update ENGINE global GATEWAY if it exists
            gateway_tag = eng.find('GATEWAY')
            if gateway_tag is not None:
                gateway_tag.text = gw
            else:
                new_gw_tag = ET.SubElement(eng, 'GATEWAY')
                new_gw_tag.text = gw
                
            # 2. Find the FastEthernet port
            # Note: in PT, PORT tags are scattered in iterators, we need to find them
            for port in eng.iter('PORT'):
                port_type = port.findtext('TYPE')
                if port_type == 'eCopperFastEthernet':
                    ip_tag = port.find('IP')
                    if ip_tag is not None: ip_tag.text = ip
                    else: 
                        new_ip = ET.SubElement(port, 'IP')
                        new_ip.text = ip
                        
                    subnet_tag = port.find('SUBNET')
                    if subnet_tag is not None: subnet_tag.text = subnet_mask
                    else:
                        new_subnet = ET.SubElement(port, 'SUBNET')
                        new_subnet.text = subnet_mask
                        
                    port_gw_tag = port.find('PORT_GATEWAY')
                    if port_gw_tag is not None: port_gw_tag.text = gw
                    else:
                        new_port_gw = ET.SubElement(port, 'PORT_GATEWAY')
                        new_port_gw.text = gw
                        
                    port_dhcp = port.find('PORT_DHCP_ENABLE')
                    if port_dhcp is not None: port_dhcp.text = 'false'
                    
                    print(f"Updated {name}: IP={ip}, Mask={subnet_mask}, GW={gw}")

tree.write('/tmp/laba2_modified.xml', encoding='utf-8', xml_declaration=True)
print("Finished writing /tmp/laba2_modified.xml")
